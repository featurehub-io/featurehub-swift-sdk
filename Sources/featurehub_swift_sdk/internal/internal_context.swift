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
  override func build() async throws -> ClientContext {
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

/// The context is for another user. With a server evaluated key a config is only ever for one, so close it and create a
/// new one for the other user.
public struct AnotherUserError: Error, LocalizedError, Equatable {
  public var errorDescription: String? {
    "This is for one user only, as the features are evaluated for the context that is sent, and the context is now "
      + "another user's (signing in and signing out count). Close this one and create a new one for the other user. "
      + "Set the user key before the context is first built, or the provider is given."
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
  // Who this is for, which is decided once. No key is an anonymous user.
  private var userKey: String?
  private var userDecided = false
  // what to go back to when a change isn't allowed
  private var acceptedAttributes: [String: [String]] = [:]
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
  override func build() async throws -> ClientContext {
    try await build(connecting: false)
  }

  /// - Parameter connecting: this is only to connect, which `start()` does in the background. The application may not
  ///   have said who the user is by then, so not knowing doesn't make them anonymous.
  internal func build(connecting: Bool) async throws -> ClientContext {
    // wait for this context to reach the edge, even if an earlier build queued it
    if let change = try queueContextChange(connecting: connecting) {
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

  private static func user(_ attributes: [String: [String]]) -> String {
    (attributes[ContextKeys.userKey.rawValue] ?? []).joined(separator: ",")
  }

  /// whether these are the attributes of someone other than the user this is for
  internal func isAnotherUser(_ attributes: [String: [String]]) -> Bool {
    buildLock.synchronized { isNotOurs(attributes) }
  }

  // callers must hold the lock. Strings that look the same are equal, but they are different user keys.
  private func isNotOurs(_ attributes: [String: [String]]) -> Bool {
    userDecided && !ServerEvalFeatureContext.user(attributes).utf8.elementsEqual((userKey ?? "").utf8)
  }

  // works out the header for the attributes as they are now and, if it has changed, queues it to
  // be sent to the edge after any earlier change. Returns the change to wait for. It throws, and the context is what
  // it was, if they are another user's.
  internal func queueContextChange(connecting: Bool = false, to replacement: [String: [String]]? = nil) throws -> Task<Void, Never>? {
    buildLock.lock()
    defer { buildLock.unlock() }

    let attrs = replacement ?? attributes
    if isNotOurs(attrs) {
      if replacement == nil {
        replaceAttributes(acceptedAttributes)
      }
      throw AnotherUserError()
    }
    if !userDecided {
      let user = ServerEvalFeatureContext.user(attrs)
      userDecided = !connecting || !user.isEmpty
      userKey = user
    }
    acceptedAttributes = attrs
    if replacement != nil {
      replaceAttributes(attrs)
    }
    let newHeader = EvaluationAttributes.header(attrs) ?? ""

    var onlyStored = false
    if (newHeader == oldHeader) && (oldHeader != nil) {
      onlyStored = (internalRepo as? Repository)?.onlyHasStoredFeatures ?? false
      // unchanged, but it may not have its features yet, and until it does we still have the old ones
      if changesFinished < changesQueued || ((internalRepo.readiness == .ready || featuresAreCurrent) && !onlyStored) {
        return lastContextChange
      }
      // its request failed, and we have been asked again
    }

    logger.trace("the context has changed")
    // tell the edge first, so no more responses for the old context can arrive. The last may just have done.
    (edge as? ContextChangeAware)?.contextChangeQueued()
    let hadFeatures = featuresAreCurrent
    let previousHeader = oldHeader
    oldHeader = newHeader
    if !onlyStored { // a store's are for this context, so stay in use
      internalRepo.contextChanging()
    }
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
