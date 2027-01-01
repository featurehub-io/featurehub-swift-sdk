import Combine
import Foundation
import OpenFeature
@_spi(FeatureHub) import featurehub_swift_sdk

/// Gives OpenFeature its flags from FeatureHub.
///
/// ```swift
/// let config = try EdgeFeatureHubConfig(url, [apiKey]).streaming()
/// await OpenFeatureAPI.shared.setProviderAndWait(provider: FeatureHubProvider(config), initialContext: context)
/// ```
///
/// When the provider is shut down it closes the config, so use a new config for another provider.
///
/// A server evaluated key is for one user, whose targeting key has to be in the initial context: without one they are
/// anonymous. Their other attributes can change, but a context for another user, which signing in or out gives, is an
/// error. Give OpenFeature a new provider, with a new config, for them. The provider sets the context, so don't also
/// change it from the same config.
public final class FeatureHubProvider: FeatureProvider, @unchecked Sendable {
  private struct Metadata: ProviderMetadata {
    let name: String? = "FeatureHub"
  }

  private enum Phase {
    case idle, starting, timedOut, running, fatal, closed
  }

  // a context whose features we don't have yet
  private struct Change {
    let id: Int
    let header: String
    // we said it had changed without them, so have to say when they come
    var late = false
  }

  public let hooks: [any Hook] = []
  public let metadata: ProviderMetadata = Metadata()

  private let config: EdgeFeatureHubConfig
  private let waitForReady: TimeInterval
  private let sendsContext: Bool
  private let tracker = ProviderStatusTracker()

  // guards everything below. Events are sent while holding it, which keeps them in the order things happened;
  // the tracker passes them on from a queue of its own.
  private let lock = NSRecursiveLock()
  private var phase = Phase.idle
  private var change: Change?
  // the context we last asked for
  private var header: String?
  // until when its features are waited for, which asking again doesn't put off, and until when the old context's
  // can be used meanwhile, which another try doesn't either
  private var waitUntil = DispatchTime.now()
  private var previousUntil = DispatchTime.now()
  // the application's context is one we can't send. Until it gives us another nothing is news to it.
  private var rejected = false
  private static let closedMessage = "The provider has been shut down. Create a new FeatureHubProvider, with a new config, to start again."
  // so that what is left of an earlier initialisation or context change can tell that it is
  private var lastId = 0
  private var waiters: [OneShot] = []
  private var listeners: [FeatureHubListener] = []
  // the features that the application knows about
  private var known: [String: FeatureState] = [:]
  // and the context they were for
  private var knownHeader: String?
  private var toldStale = false

  /// - Parameters:
  ///   - config: where the features come from. Choose how it gets them (streaming or polling) beforehand.
  ///   - waitForReady: how many seconds to wait for the features when starting, and when the context changes
  public init(_ config: EdgeFeatureHubConfig, waitForReady: TimeInterval = 10) {
    self.config = config
    self.waitForReady = waitForReady
    sendsContext = !config.clientEval
  }

  deinit {
    listeners.forEach { $0.cancel() }
  }

  public var status: ProviderStatus {
    tracker.status
  }

  public func observe() -> AnyPublisher<ProviderEvent, Never> {
    tracker.observe()
  }

  // MARK: lifecycle

  public func initialize(initialContext: EvaluationContext?) -> Future<Void, Never> {
    lock.lock()
    defer { lock.unlock() }

    lastId += 1
    let id = lastId
    phase = .starting
    change = nil
    toldStale = false
    rejected = false

    if config.isClosed {
      phase = .closed
      tracker.send(.error(ProviderEventDetails(message: FeatureHubProvider.closedMessage, errorCode: .providerFatal)))
      return done()
    }

    let attributes: EvaluationAttributes
    do {
      let given = try EvaluationAttributes(openFeature: initialContext)
      try config.checkUser(given)
      attributes = given
    } catch where sendsContext {
      // there is nothing to ask for until there is a context we can send
      header = nil
      reject(error)
      return done()
    } catch {
      attributes = EvaluationAttributes() // each flag is evaluated for the context it is given
    }

    listen()
    header = attributes.header ?? ""
    _ = timeLeft(unchanged: false)
    // not waited for, as it takes as long as the server does
    _ = try? config.changeContext(attributes)
    listenForGivingUp()
    return waitToStart(id)
  }

  // callers must hold the lock. How long to wait for the features of the context that has been asked for
  private func timeLeft(unchanged: Bool) -> TimeInterval {
    let now = DispatchTime.now()
    if !unchanged {
      previousUntil = now + waitForReady
    }
    // if it had given up already then this is another try
    if !unchanged || waitUntil <= now {
      waitUntil = now + waitForReady
    }
    return Double(waitUntil.uptimeNanoseconds - now.uptimeNanoseconds) / 1_000_000_000
  }

  // callers must hold the lock
  private func waitToStart(_ id: Int) -> Future<Void, Never> {
    wait(timeLeft(unchanged: true)) { provider in
      if provider.lastId == id && provider.phase == .starting {
        provider.phase = .timedOut
        provider.tracker.send(.error(ProviderEventDetails(
          message: "FeatureHub did not become ready within \(provider.waitForReady) seconds", errorCode: .general)))
      }
    }
  }

  // callers must hold the lock. The request for the context failed and nothing will make another, so there is
  // nothing to wait for. Asking for the context again does make one.
  private func giveUp() {
    let now = DispatchTime.now()
    (waitUntil, previousUntil) = (now, now)
    if phase == .starting {
      phase = .timedOut
      tracker.send(.error(ProviderEventDetails(
        message: "FeatureHub could not be asked for the features, and with an interval of 0 won't be again", errorCode: .general)))
    } else if let waiting = change, !waiting.late {
      change?.late = true
      tracker.send(.contextChanged(nil))
    }
    finishWaiting()
  }

  public func onContextSet(oldContext: EvaluationContext?, newContext: EvaluationContext) -> Future<Void, Never> {
    lock.lock()
    defer { lock.unlock() }

    // otherwise there is nothing to fetch, each flag is evaluated for the context it is given
    guard sendsContext, ![.idle, .fatal, .closed].contains(phase) else {
      return done()
    }

    let attributes: EvaluationAttributes
    do {
      let given = try EvaluationAttributes(openFeature: newContext)
      try config.checkUser(given)
      attributes = given
    } catch {
      reject(error)
      return done()
    }

    let wasRejected = rejected
    rejected = false
    listen()
    let newHeader = attributes.header ?? ""
    let unchanged = newHeader == header
    if unchanged && phase == .running && config.repository.readiness == .ready {
      // which only asks again if the features are a store's, as the request for FeatureHub's failed
      _ = try? config.changeContext(attributes)
      if wasRejected {
        contextChanged()
        settle() // whatever we didn't say meanwhile
      }
      return done()
    }

    header = newHeader
    let left = timeLeft(unchanged: unchanged)
    _ = try? config.changeContext(attributes)
    listenForGivingUp()
    guard phase == .running else {
      // it hasn't started yet, and this is now what it is starting with
      guard wasRejected else {
        return wait(left) { _ in }
      }
      lastId += 1
      phase = .starting
      return waitToStart(lastId)
    }

    if stopped {
      change = nil
      contextChanged()
      settle()
      return done()
    }

    lastId += 1
    let id = lastId
    change = Change(id: id, header: newHeader)
    tracker.send(.reconciling(nil))
    return wait(left) { provider in
      if provider.change?.id == id {
        provider.change?.late = true
        provider.tracker.send(.contextChanged(nil))
      }
    }
  }

  public func shutdown() -> Future<Void, Never> {
    // with nothing locked, as the connection and the stores can be the application's own
    startShuttingDown()()
    return done()
  }

  private func startShuttingDown() -> () -> Void {
    lock.lock()
    defer { lock.unlock() }

    lastId += 1
    phase = .idle
    change = nil
    header = nil
    listeners.forEach { $0.cancel() }
    listeners = []
    finishWaiting()
    tracker.reset()
    return config.startClosing()
  }

  private func done() -> Future<Void, Never> {
    Future { $0(.success(())) }
  }

  // callers must hold the lock. The context is one we can't send, or is another user's, so there is no longer one on its way
  private func reject(_ error: Error) {
    lastId += 1
    rejected = true
    change = nil
    if phase == .starting {
      phase = .timedOut
    }
    tracker.send(.error(ProviderEventDetails(message: error.localizedDescription, errorCode: .invalidContext)))
    finishWaiting()
  }

  // callers must hold the lock. Waits for the features
  private func wait(_ seconds: TimeInterval, _ timedOut: @escaping (FeatureHubProvider) -> Void) -> Future<Void, Never> {
    let waiter = OneShot()
    waiters.append(waiter)
    return Future { promise in
      Task { [self] in
        self.settle() // they may be here already
        let asking = self.config.askAgainWhileWaiting()
        await waiter.wait(seconds)
        asking?.cancel()
        self.settle()
        self.locked {
          self.waiters.removeAll { $0 === waiter }
          timedOut(self)
        }
        promise(.success(()))
      }
    }
  }

  private func locked(_ block: () -> Void) {
    lock.lock()
    defer { lock.unlock() }
    block()
  }

  /// how many calls are waiting for features
  internal var waiting: Int {
    lock.lock()
    defer { lock.unlock() }
    return waiters.count
  }

  private func finishWaiting() {
    waiters.forEach { $0.fire() }
    waiters = []
  }

  // MARK: events

  private func listen() {
    if listeners.isEmpty {
      listeners = [config.onChange { [weak self] in self?.settle() }]
    }
  }

  // once there is something that could
  private func listenForGivingUp() {
    config.onGivenUp { [weak self] in self?.settle() }
  }

  // there will be no more features
  private var stopped: Bool {
    config.connectionFailed || config.environmentStale
  }

  /// Looks at how things are now, and tells the application about what is different. What was heard doesn't
  /// matter, as by the time we hear it something else may have happened.
  private func settle() {
    lock.lock()
    defer { lock.unlock() }

    let readiness = config.repository.readiness
    switch phase {
    case .idle, .fatal, .closed:
      return
    case .starting, .timedOut:
      if readiness == .failed {
        phase = .fatal
        tracker.send(.error(ProviderEventDetails(message: "FeatureHub rejected the connection", errorCode: .providerFatal)))
        finishWaiting()
        return
      }
      // stopping with the first features still leaves us with them
      guard !rejected, readiness == .ready || (stopped && readiness == .stalled) else {
        if !rejected && config.hasGivenUp {
          giveUp()
        }
        return
      }
      phase = .running
      (known, knownHeader) = (held(), header)
      tracker.send(.ready(nil))
      finishWaiting()
    case .running where rejected:
      return
    case .running:
      if let waiting = change {
        guard readiness == .ready || stopped else {
          if config.hasGivenUp {
            giveUp()
          }
          return
        }
        change = nil
        (known, knownHeader) = (held(), header)
        if !waiting.late {
          contextChanged()
        } else if config.featuresHeader == waiting.header {
          // the application has been using its defaults, and nothing else would tell it to look again
          tracker.send(.configurationChanged(ProviderEventDetails(flagsChanged: known.keys.sorted())))
        }
        finishWaiting()
      } else if header != nil && (!sendsContext || readiness == .ready || stopped) {
        let now = held()
        // that they differ from another context's isn't a change
        let changed = knownHeader != header ? [] : Set(known.keys).union(now.keys).filter { differs(known[$0], now[$0]) }
        (known, knownHeader) = (now, header)
        if !changed.isEmpty {
          tracker.send(.configurationChanged(ProviderEventDetails(flagsChanged: changed.sorted())))
        }
      }
    }

    if stopped && !toldStale {
      toldStale = true
      tracker.send(.stale(ProviderEventDetails(message: "The features won't be updated any more")))
    }
  }

  // callers must hold the lock
  private func contextChanged() {
    tracker.send(.contextChanged(nil))
    if toldStale {
      // that made our status ready, and we aren't
      tracker.send(.stale(nil))
    }
  }

  private func held() -> [String: FeatureState] {
    Dictionary(config.featureStates.map { ($0.key, $0) }) { $1 }
  }

  // a server evaluated feature can change without having a new version
  private func differs(_ old: FeatureState?, _ new: FeatureState?) -> Bool {
    guard let old = old, let new = new else {
      return (old == nil) != (new == nil)
    }
    return old.version != new.version || old.value != new.value || (old.l ?? false) != (new.l ?? false) || old.v != new.v
      || old.id != new.id || old.type != new.type || (old.strategies ?? []) != (new.strategies ?? [])
  }

  // MARK: evaluation

  public func getBooleanEvaluation(key: String, defaultValue: Bool, context: EvaluationContext?) throws -> ProviderEvaluation<Bool> {
    try resolve(key, defaultValue, context, FlagKinds.boolean)
  }

  public func getStringEvaluation(key: String, defaultValue: String, context: EvaluationContext?) throws -> ProviderEvaluation<String> {
    try resolve(key, defaultValue, context, FlagKinds.string)
  }

  public func getIntegerEvaluation(key: String, defaultValue: Int64, context: EvaluationContext?) throws -> ProviderEvaluation<Int64> {
    try resolve(key, defaultValue, context, FlagKinds.integer)
  }

  public func getDoubleEvaluation(key: String, defaultValue: Double, context: EvaluationContext?) throws -> ProviderEvaluation<Double> {
    try resolve(key, defaultValue, context, FlagKinds.double)
  }

  public func getObjectEvaluation(key: String, defaultValue: Value, context: EvaluationContext?) throws -> ProviderEvaluation<Value> {
    try resolve(key, defaultValue, context, FlagKinds.object)
  }

  /// Throws if there are no features to use for the context.
  /// - Returns: true if the features are for the previous context, as this one's haven't arrived
  private func usingPrevious(_ attributes: EvaluationAttributes, _ feature: HeldFeature) throws -> Bool {
    guard sendsContext else {
      return false
    }

    lock.lock()
    defer { lock.unlock() }
    let wanted = attributes.header ?? ""
    guard let held = feature.header else {
      throw OpenFeatureError.providerNotReadyError
    }
    if stopped {
      // they are the last there will be, so are only any use to the context they are for
      guard held == wanted else {
        throw OpenFeatureError.providerNotReadyError
      }
      return false
    }
    if feature.readiness == .ready && held == wanted {
      return false
    }
    if change != nil && .now() >= previousUntil {
      throw OpenFeatureError.providerNotReadyError
    }
    return true
  }

  private func resolve<T>(_ key: String, _ defaultValue: T, _ context: EvaluationContext?, _ kind: FlagKind<T>) throws -> ProviderEvaluation<T> {
    lock.lock()
    let (phase, rejected) = (self.phase, self.rejected)
    lock.unlock()
    switch phase {
    case .idle: throw OpenFeatureError.providerNotReadyError
    case .closed: throw OpenFeatureError.providerFatalError(message: FeatureHubProvider.closedMessage)
    case .timedOut where rejected:
      // there is nothing to ask for until there is a context we can send
      let valid = (try? EvaluationAttributes(openFeature: context)).map { !config.isAnotherUser($0) } ?? false
      throw valid ? OpenFeatureError.providerNotReadyError : OpenFeatureError.invalidContextError
    case .starting, .timedOut:
      if let attributes = try? EvaluationAttributes(openFeature: context), config.isAnotherUser(attributes) {
        throw OpenFeatureError.invalidContextError
      }
      // the first request may have failed, and with passive polling this is all that makes another
      config.refreshIfStale()
      throw OpenFeatureError.providerNotReadyError
    case .fatal: throw OpenFeatureError.providerFatalError(message: "FeatureHub rejected the connection")
    case .running: break
    }

    guard let attributes = try? EvaluationAttributes(openFeature: context), !config.isAnotherUser(attributes) else {
      throw OpenFeatureError.invalidContextError
    }
    config.refreshIfStale()
    // looked at once, as another context's features may arrive at any time
    let held = config.held(key)
    let previous = try usingPrevious(attributes, held)

    let found = config.evaluate(key, held, attributes)
    guard let state = found.state else {
      throw OpenFeatureError.flagNotFoundError(key: key)
    }

    var result = ProviderEvaluation(value: defaultValue, flagMetadata: metadata(of: state))
    do {
      guard state.type == kind.type else {
        throw OpenFeatureError.typeMismatchError
      }
      result.variant = found.strategyId
      if let value = found.value {
        result.value = try kind.convert(value)
        result.reason = (found.strategyId == nil ? Reason.staticReason : found.split ? .split : .targetingMatch).rawValue
      } else {
        result.reason = Reason.disabled.rawValue
      }
      if previous {
        result.reason = Reason.stale.rawValue
      }
    } catch let error as OpenFeatureError {
      // returned rather than thrown, as throwing it would lose the metadata
      result.variant = nil
      result.reason = Reason.error.rawValue
      result.errorCode = error.errorCode()
      result.errorMessage = "\(error)"
    }
    return result
  }

  private func metadata(of state: FeatureState) -> FlagMetadata {
    var metadata = (state.fp ?? [:]).mapValues { FlagMetadataValue.string($0) }
    if let version = state.version, version >= 0 {
      metadata["featureVersion"] = .integer(version)
    }
    if let type = state.type {
      metadata["featureType"] = .string(type.rawValue)
    }
    return metadata
  }

  // MARK: tracking

  /// Gives the event to the config's usage plugins. It isn't sent to FeatureHub.
  public func track(key: String, context: (any EvaluationContext)?, details: (any TrackingEventDetails)?) {
    lock.lock()
    let started = phase != .idle
    lock.unlock()
    guard started, let attributes = try? EvaluationAttributes(openFeature: context) else {
      return
    }

    var params = (details?.asMap() ?? [:]).compactMapValues { $0.plain }
    if let value = details?.getValue() {
      params["value"] = value
    }
    config.recordUsage(key, attributes: attributes, params: params)
  }
}
