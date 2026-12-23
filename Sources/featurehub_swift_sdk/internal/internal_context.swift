import Foundation

internal enum ContextKeys: String {
  case userKey = "userkey", session = "session", country = "country", platform = "platform", device = "device", version = "version"
}

internal protocol InternalContext: ClientContext {
  func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) async
  // what to evaluate features for
  var evaluationAttributes: EvaluationAttributes { get }
}

// an edge which sends the attributes themselves rather than the header made from them
internal protocol ContextAttributesAware {
  func context_change(_ newHeader: String, attributes: [String: [String]]) async
}

internal class ClientEvalFeatureContext: BaseClientContext, InternalContext {
  let edge: EdgeService
  let internalRepo: InternalFeatureRepository

  public init(_ repo: InternalFeatureRepository, _ edge: EdgeService) {
    self.edge = edge
    internalRepo = repo
    super.init(repo)
  }

  @discardableResult
  override func build() async -> ClientContext {
    self
  }

  // each use of a feature is a chance for the edge to see if the features need refreshing
  override func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) async {
    await edge.poll()
  }

  override func feature(_ key: String) -> RepositoryFeatureState {
    internalRepo.feat(key).withContext(ctx: self)
  }
}

internal class ServerEvalFeatureContext: BaseClientContext, InternalContext {
  // build() can be called from several tasks at once (start() kicks one off in the background),
  // so the header we last sent and the queue of context changes are guarded
  private let buildLock = NSLock()
  private var oldHeader: String?
  // context changes are sent to the edge one at a time and in the order they were made, so the
  // edge always ends up with the most recent context
  private var lastContextChange: Task<Void, Never>?
  // how many of those changes have been made, and how many have finished
  private var changesQueued = 0
  private var changesFinished = 0
  /// how many seconds build() waits for the features, however they come
  internal var buildLimit: TimeInterval = 30
  // the context the features were for when it last changed
  private var heldHeader: String?
  let edge: EdgeService
  let internalRepo: InternalFeatureRepository

  public init(_ repo: InternalFeatureRepository, _ edge: EdgeService) {
    self.edge = edge
    internalRepo = repo
    super.init(repo)
  }

  private var featuresAreCurrent: Bool {
    (internalRepo as? Repository)?.featuresAreForContext ?? false
  }

  // the header of the context that the features we have are for, nil if there aren't any
  internal var featuresHeader: String? {
    buildLock.synchronized { featuresAreCurrent ? oldHeader ?? "" : heldHeader }
  }

  internal func held(_ key: String, _ repo: Repository) -> HeldFeature {
    // the context can't change while we have this lock
    buildLock.synchronized {
      let held = repo.held(key)
      return HeldFeature(state: held.state, header: held.forContext ? oldHeader ?? "" : heldHeader, readiness: held.readiness)
    }
  }

  @discardableResult
  override func build() async -> ClientContext {
    // wait for this context to reach the edge, even if an earlier build queued it
    if let change = queueContextChange() {
      let finished = OneShot()
      Task {
        var waitingFor: Task<Void, Never>? = change
        while let change = waitingFor {
          await change.value
          // if it has changed again meanwhile, it is that change which brings the features for how it is now
          let last = buildLock.synchronized { lastContextChange }
          waitingFor = last == change ? nil : last
        }
        finished.fire()
      }
      await finished.wait(buildLimit)
    }

    return self
  }

  // works out the header for the attributes as they are now and, if it has changed, queues it to
  // be sent to the edge after any earlier change. Returns the change to wait for.
  internal func queueContextChange() -> Task<Void, Never>? {
    buildLock.lock()
    defer { buildLock.unlock() }

    let attrs = attributes
    let newHeader = EvaluationAttributes.header(attrs) ?? ""

    if (newHeader == oldHeader) && (oldHeader != nil) {
      // unchanged, but it may not have its features yet, and until it does we still have the old ones
      if changesFinished < changesQueued || internalRepo.readiness == .ready {
        return lastContextChange
      }
      // its request failed, and we have been asked again
    }

    logger.trace("server eval context, header changed to \(newHeader)")
    // tell the edge first, so no more responses for the old context can arrive. The last may just have done.
    (edge as? ContextChangeAware)?.contextChangeQueued()
    let hadFeatures = featuresAreCurrent
    let previousHeader = oldHeader
    oldHeader = newHeader
    internalRepo.contextChanging()
    if hadFeatures {
      heldHeader = previousHeader ?? (featuresAreCurrent ? newHeader : "")
    }

    changesQueued += 1
    let previous = lastContextChange
    let edge = self.edge
    let change = Task {
      await previous?.value
      if let edge = edge as? ContextAttributesAware {
        await edge.context_change(newHeader, attributes: attrs)
      } else {
        await edge.context_change(newHeader)
      }
      self.buildLock.synchronized { self.changesFinished += 1 }
    }

    lastContextChange = change
    return change
  }

  override func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) async {
    await edge.poll()
  }

  // we override this to pass ourselves as context so that the refresh of the cache can happen
  override func feature(_ key: String) -> RepositoryFeatureState {
    internalRepo.feat(key).withContext(ctx: self)
  }
}
