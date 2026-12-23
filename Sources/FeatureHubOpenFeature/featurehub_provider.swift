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
/// When the provider is shut down it closes the config, so use a new config for another provider. With a server
/// evaluated key FeatureHub is only asked for one context's features at a time, and the provider sets which, so
/// don't also change a context from the same config.
public final class FeatureHubProvider: FeatureProvider, @unchecked Sendable {
  private struct Metadata: ProviderMetadata {
    let name: String? = "FeatureHub"
  }

  private enum Phase {
    case idle, starting, timedOut, running, fatal
  }

  // a context whose features we don't have yet
  private struct Change {
    let id: Int
    let header: String
    let deadline: DispatchTime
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
  // so that what is left of an earlier initialisation or context change can tell that it is
  private var lastId = 0
  private var waiters: [OneShot] = []
  private var listeners: [FeatureHubListener] = []
  // the features that the application knows about
  private var known: [String: FeatureState] = [:]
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

    let attributes: EvaluationAttributes
    do {
      attributes = try EvaluationAttributes(openFeature: initialContext)
    } catch where sendsContext {
      // there is nothing to ask for until there is a context we can send
      phase = .running
      tracker.send(.error(invalid(error)))
      return done()
    } catch {
      attributes = EvaluationAttributes() // each flag is evaluated for the context it is given
    }

    listen()
    header = attributes.header ?? ""
    // not waited for, as it takes as long as the server does
    config.changeContext(attributes)
    return wait { provider in
      if provider.lastId == id && provider.phase == .starting {
        provider.phase = .timedOut
        provider.tracker.send(.error(ProviderEventDetails(
          message: "FeatureHub did not become ready within \(provider.waitForReady) seconds", errorCode: .general)))
      }
    }
  }

  public func onContextSet(oldContext: EvaluationContext?, newContext: EvaluationContext) -> Future<Void, Never> {
    lock.lock()
    defer { lock.unlock() }

    // otherwise there is nothing to fetch, each flag is evaluated for the context it is given
    guard sendsContext, phase != .idle else {
      return done()
    }

    let attributes: EvaluationAttributes
    do {
      attributes = try EvaluationAttributes(openFeature: newContext)
    } catch {
      tracker.send(.error(invalid(error)))
      return done()
    }

    listen()
    let newHeader = attributes.header ?? ""
    let unchanged = newHeader == header
    if unchanged && phase == .running && config.repository.readiness == .ready {
      if status == .error { // the last one was invalid
        tracker.send(.contextChanged(nil))
      }
      return done()
    }

    header = newHeader
    config.changeContext(attributes)
    guard phase == .running else {
      return wait { _ in } // it hasn't started yet, and this is now what it is starting with
    }

    if stopped {
      change = nil
      contextChanged()
      return done()
    }

    lastId += 1
    let id = lastId
    // asking again for the same context doesn't give us any longer to answer with the old one's features
    let deadline = unchanged ? change?.deadline : nil
    change = Change(id: id, header: newHeader, deadline: deadline ?? .now() + waitForReady)
    tracker.send(.reconciling(nil))
    return wait { provider in
      if provider.change?.id == id {
        provider.change?.late = true
        provider.tracker.send(.contextChanged(nil))
      }
    }
  }

  public func shutdown() -> Future<Void, Never> {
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
    config.close()
    return done()
  }

  private func done() -> Future<Void, Never> {
    Future { $0(.success(())) }
  }

  // callers must hold the lock. Waits for the features, for as long as we were told to
  private func wait(_ timedOut: @escaping (FeatureHubProvider) -> Void) -> Future<Void, Never> {
    let waiter = OneShot()
    waiters.append(waiter)
    let seconds = waitForReady
    return Future { promise in
      Task { [self] in
        self.settle() // they may be here already
        await waiter.wait(seconds)
        self.settle()
        self.locked { timedOut(self) }
        promise(.success(()))
      }
    }
  }

  private func locked(_ block: () -> Void) {
    lock.lock()
    defer { lock.unlock() }
    block()
  }

  private func finishWaiting() {
    waiters.forEach { $0.fire() }
    waiters = []
  }

  private func invalid(_ error: Error) -> ProviderEventDetails {
    ProviderEventDetails(message: error.localizedDescription, errorCode: .invalidContext)
  }

  // MARK: events

  private func listen() {
    if listeners.isEmpty {
      let repository = config.repository
      listeners = [
        repository.addReadinessListener { [weak self] _ in self?.settle() },
        repository.addConnectionEventListener { [weak self] _ in self?.settle() },
        repository.addFeaturesChangedListener { [weak self] _ in self?.settle() },
      ]
    }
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
    case .idle, .fatal:
      return
    case .starting, .timedOut:
      if readiness == .failed {
        phase = .fatal
        tracker.send(.error(ProviderEventDetails(message: "FeatureHub rejected the connection", errorCode: .providerFatal)))
        finishWaiting()
        return
      }
      // stopping with the first features still leaves us with them
      guard readiness == .ready || (stopped && readiness == .stalled) else {
        return
      }
      phase = .running
      known = held()
      tracker.send(.ready(nil))
      finishWaiting()
    case .running:
      if let waiting = change {
        guard readiness == .ready || stopped else {
          return
        }
        change = nil
        known = held()
        if !waiting.late {
          contextChanged()
        } else if config.featuresHeader == waiting.header {
          // the application has been using its defaults, and nothing else would tell it to look again
          tracker.send(.configurationChanged(ProviderEventDetails(flagsChanged: known.keys.sorted())))
        }
        finishWaiting()
      } else if header != nil && (!sendsContext || readiness == .ready || stopped) {
        let now = held()
        let changed = Set(known.keys).union(now.keys).filter { differs(known[$0], now[$0]) }
        known = now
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
      || old.id != new.id || old.type != new.type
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
    if let change = change, .now() >= change.deadline {
      throw OpenFeatureError.providerNotReadyError
    }
    return true
  }

  private func resolve<T>(_ key: String, _ defaultValue: T, _ context: EvaluationContext?, _ kind: FlagKind<T>) throws -> ProviderEvaluation<T> {
    lock.lock()
    let phase = self.phase
    lock.unlock()
    switch phase {
    case .idle: throw OpenFeatureError.providerNotReadyError
    case .starting, .timedOut:
      // the first request may have failed, and with passive polling this is all that makes another
      config.refreshIfStale()
      throw OpenFeatureError.providerNotReadyError
    case .fatal: throw OpenFeatureError.providerFatalError(message: "FeatureHub rejected the connection")
    case .running: break
    }

    guard let attributes = try? EvaluationAttributes(openFeature: context) else {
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
