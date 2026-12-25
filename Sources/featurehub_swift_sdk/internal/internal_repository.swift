import AnyCodable
import Foundation

internal protocol InternalFeatureRepository: FeatureRepository {
  // there are no features, but the keys were valid
  func empty() -> Void

  func feat(_ key: String) -> FeatureStateHolder
  func findInterceptor(_ key: String, locked: Bool) -> InterceptorValue?

  // the context is changing, so the features we have are for the old one
  func contextChanging()

  func updateFeatures(_ features: [FeatureState])
  func updateFeature(_ state: FeatureState)
  func deleteFeature(_ feature: FeatureState)

  func notify(status: SSEResultState?) -> Void
  // there won't be any more updates, as nobody is using the environment
  func markEnvironmentStale()
}

/// Where a source of features other than FeatureHub gives them to the SDK
public protocol FeatureReceiver: AnyObject {
  /// all of the features there are. Any others are removed.
  func receive(features: [FeatureState], source: String)
  /// a feature that is new, or has changed
  func receive(feature: FeatureState, source: String)
  /// a feature that has been deleted
  func receive(deleted: FeatureState, source: String)
  /// the source has failed and won't send anything more
  func receiveFailure()
  /// the source has stopped, and the features it has sent are the last there will be
  func markEnvironmentStale()
}

/// Supplies values for features instead of FeatureHub, while developing for example. It is only asked
/// about features that exist, and the first one registered that has a value is used.
public protocol FeatureValueInterceptor {
  func match(_ key: String) -> InterceptorValue?
}

internal class ValueInterceptor {
  let allowOverrideLock: Bool
  let valueInterceptor: FeatureValueInterceptor

  init(allowOverrideLock: Bool, valueInterceptor: FeatureValueInterceptor) {
    self.allowOverrideLock = allowOverrideLock
    self.valueInterceptor = valueInterceptor
  }
}

internal class Repository: InternalFeatureRepository, FeatureReceiver {
  // the edge service updates us from its own task while the application reads features
  // from whatever thread it likes, so every access to the state below has to be serialised
  private let lock = NSRecursiveLock()
  // these are the features (by key) and the features that we may pretend
  // exist (until they do, but they may never do)
  private var features: [String: FeatureStateHolder] = [:]
  // these are the actual features, so only ever holders which have one
  private var ids: [UUID: FeatureStateHolder] = [:]
  private var _ready: Readiness = Readiness.notReady;
  private var interceptors: [ValueInterceptor] = []
  private var _hadInitialFeatures: Bool = false
  private var _connectionFailed = false
  private var _environmentStale = false
  // whether the features are the ones for the context as it is now
  private var _forContext = false
  private var _hadHubFeatures = false
  private var _contexts = 0

  // listeners are told from here, so events are sent while holding the lock to keep them in order
  private let events: DispatchQueue
  private let readinessListeners: Listeners<Readiness>
  private let connectionListeners: Listeners<ConnectionEvent>
  private let changeListeners: Listeners<Set<String>>
  private let rawListeners: Listeners<RawFeatureUpdate>

  init() {
    events = DispatchQueue(label: "io.featurehub.events")
    readinessListeners = Listeners(events)
    connectionListeners = Listeners(events)
    changeListeners = Listeners(events)
    rawListeners = Listeners(events)
  }

  func registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor) {
    lock.synchronized {
      interceptors.append(ValueInterceptor(allowOverrideLock: allowOverrideLock,
        valueInterceptor: interceptor))
    }
  }

  // used to expose the internal API
  func feat(_ key: String) -> FeatureStateHolder {
    lock.synchronized {
      if let existing = features[key] {
        return existing
      }

      logger.trace("feature \(key) doesnt exist, creating")
      let f = FeatureStateHolder(key: key, repo: self, events: events)
      features[key] = f

      return f
    }
  }

  func findInterceptor(_ key: String, locked: Bool) -> InterceptorValue? {
    // interceptors are application code, so don't hold the lock while calling them
    for interceptor in lock.synchronized({ interceptors }) where !locked || interceptor.allowOverrideLock {
      if let val = interceptor.valueInterceptor.match(key) {
        return val
      }
    }

    return nil
  }

  func state(_ key: String) -> FeatureState? {
    lock.synchronized { features[key] }?.internalState
  }

  /// all from the same moment
  func held(_ key: String) -> (state: FeatureState?, forContext: Bool, readiness: Readiness) {
    lock.synchronized { (features[key]?.internalState, _forContext, _ready) }
  }

  /// every feature that exists
  var featureStates: [FeatureState] {
    lock.synchronized { features.values.compactMap { $0.internalState } }
  }

  // MARK: readiness

  var readiness: Readiness {
    get {
      lock.synchronized {
        _ready
      }
    }
  }

  var connectionFailed: Bool {
    lock.synchronized { _connectionFailed }
  }

  var environmentStale: Bool {
    lock.synchronized { _environmentStale }
  }

  // callers must hold the lock
  private func setReadiness(_ readiness: Readiness) {
    if _ready != readiness {
      _ready = readiness
      readinessListeners.send(readiness)
    }
  }

  /// false from when the context changes until its features arrive, and before there are any
  var featuresAreForContext: Bool {
    lock.synchronized { _forContext }
  }

  func contextChanging() {
    lock.synchronized {
      _contexts += 1
      if _contexts == 1 && !_hadHubFeatures {
        // it is the first there has been, so whatever a store gave us is taken to be for it
        return
      }
      _forContext = false
      if _ready == .ready {
        setReadiness(.stalled)
      }
    }
  }

  func notify(status: SSEResultState?) {
    // the features themselves have their own calls, and losing the connection (bye) makes no
    // difference to the ones we have
    if status == .failure {
      receiveFailure()
    }
  }

  func receiveFailure() {
    lock.synchronized {
      if _connectionFailed {
        return
      }

      _connectionFailed = true
      if _ready == .ready {
        setReadiness(.stalled)
      } else if _ready == .notReady && !_hadInitialFeatures {
        setReadiness(.failed)
      }
      connectionListeners.send(.connectionFailed)
    }
  }

  func markEnvironmentStale() {
    lock.synchronized {
      if _environmentStale {
        return
      }

      logger.warning("this environment has gone stale, its features will not be updated again")
      _environmentStale = true
      if _ready == .ready {
        setReadiness(.stalled)
      }
      connectionListeners.send(.environmentStale)
    }
  }

  // MARK: listeners

  func addReadinessListener(_ listener: @escaping (Readiness) -> Void) -> FeatureHubListener {
    lock.synchronized { readinessListeners.add(listener, current: [_ready]) }
  }

  func addConnectionEventListener(_ listener: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener {
    lock.synchronized {
      connectionListeners.add(listener,
        current: (_connectionFailed ? [.connectionFailed] : []) + (_environmentStale ? [.environmentStale] : []))
    }
  }

  func addFeaturesChangedListener(_ listener: @escaping (Set<String>) -> Void) -> FeatureHubListener {
    changeListeners.add(listener)
  }

  func addRawFeatureUpdateListener(_ listener: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener {
    rawListeners.add(listener)
  }

  // MARK: updates

  // these are all of the features there are (for this context), so any we have that aren't
  // among them no longer exist
  func updateFeatures(_ features: [FeatureState]) {
    receive(features: features, source: FeatureSource.featureHub)
  }

  func updateFeature(_ state: FeatureState) {
    receive(feature: state, source: FeatureSource.featureHub)
  }

  func deleteFeature(_ feature: FeatureState) {
    receive(deleted: feature, source: FeatureSource.featureHub)
  }

  // there are no features, but the repository can be used
  func empty() {
    receive(features: [], source: FeatureSource.featureHub)
  }

  func receive(features: [FeatureState], source: String) {
    logger.trace("received features \(features)")
    let valid = features.filter { $0.isValid }

    lock.synchronized {
      rawListeners.send(.features(valid, source: source))

      // a store's features may be out of date, but these are how things are now
      let current = source == FeatureSource.featureHub
      let all = current ? newestOfEachKey(valid) : valid
      var changed = removeFeatures(except: all)
      let ids = Set(all.map { $0.id })
      for feature in all {
        changed.formUnion(update(feature, current: current, among: ids))
      }
      changed.formUnion(removeReplaced(by: all))
      if !changed.isEmpty {
        changeListeners.send(changed)
      }

      _hadInitialFeatures = true
      _hadHubFeatures = _hadHubFeatures || current
      _forContext = true
      if _ready != .failed {
        // once the connection has gone nothing will keep these up to date
        setReadiness(_connectionFailed || _environmentStale ? .stalled : .ready)
      }
    }
  }

  func receive(feature: FeatureState, source: String) {
    guard feature.isValid else {
      logger.warning("ignoring feature \(feature.key), it has no version or type")
      return
    }

    lock.synchronized {
      rawListeners.send(.feature(feature, source: source))
      let changed = update(feature, current: false)
      if !changed.isEmpty {
        changeListeners.send(changed)
      }
    }
  }

  func receive(deleted feature: FeatureState, source: String) {
    lock.synchronized {
      rawListeners.send(.deleted(feature, source: source))
      if let holder = holder(of: feature), holder.internalState != nil {
        let key = holder.key
        clear(holder)
        changeListeners.send([key])
      }
    }
  }

  // callers must hold the lock. Without its feature a holder is only found by its key, as whatever is next
  // given that key is another feature.
  private func clear(_ holder: FeatureStateHolder) {
    if let state = holder.internalState {
      ids.removeValue(forKey: state.id)
    }
    if let current = features[holder.key], current !== holder {
      // another feature was renamed to its key
      current.addFollower(holder)
      holder.setFeatureState(current.internalState)
    } else {
      holder.setFeatureState(nil)
    }
  }

  // callers must hold the lock. One with the same key but a different id is a feature made again since.
  private func holder(of feature: FeatureState) -> FeatureStateHolder? {
    if !feature.featureId.isEmpty {
      if let holder = ids[feature.id] {
        return holder
      }
      if let held = features[feature.key]?.internalState, !held.featureId.isEmpty {
        return nil
      }
    }
    return features[feature.key]
  }

  // several environments can each have a feature with the same key, and if we used them all each would
  // replace the other every time we polled
  private func newestOfEachKey(_ features: [FeatureState]) -> [FeatureState] {
    var newest: [String: FeatureState] = [:]
    for feature in features where (newest[feature.key]?.version ?? -1) <= (feature.version ?? 0) {
      newest[feature.key] = feature
    }
    return Array(newest.values)
  }

  // callers must hold the lock. Returns the keys that changed. A feature with the same key as another but a
  // different id is a new one, made after the other was deleted, and its version starts again. Only a
  // current set of all of the features shows which of the two it is that still exists.
  private func update(_ state: FeatureState, current: Bool, among set: Set<UUID> = []) -> Set<String> {
    let holder = ids[state.id] ?? feat(state.key)
    let oldKey = holder.key
    let renamed = oldKey != state.key
    // another feature that has the key this one is renamed to. If it is in the same set it is dealt with itself.
    var replaced: FeatureStateHolder?

    if let held = holder.internalState {
      let (heldVersion, newVersion) = (held.version ?? -1, state.version ?? 0)
      if heldVersion > newVersion && !(current && held.id != state.id) {
        return []
      }
      if renamed, let other = features[state.key], other !== holder, let taken = other.internalState, !set.contains(taken.id) {
        if !current && (taken.version ?? -1) > newVersion {
          return []
        }
        replaced = other
      }
      // a server evaluated feature can change its value without changing its version, one that is renamed keeps its
      // version, and one from a store may not be quite the same as FeatureHub's
      if !renamed && heldVersion == newVersion && held.value == state.value && held.v == state.v && (held.l ?? false) == (state.l ?? false)
          && held.featureId == state.featureId && held.type == state.type && (held.strategies ?? []) == (state.strategies ?? []) {
        return []
      }
      if held.id != state.id {
        ids.removeValue(forKey: held.id)
      }
    }

    ids[state.id] = holder // so we can find it again if its key is renamed

    // if the key has changed, deal with it
    if renamed {
      // another feature may have taken the old key since
      if features[oldKey] === holder {
        features.removeValue(forKey: oldKey)
      }
      // the application may have asked for the new key before there was a feature with it
      if let placeholder = features[state.key], placeholder !== holder, placeholder.internalState == nil {
        holder.addFollower(placeholder)
      }
      features[state.key] = holder
    }

    holder.setFeatureState(state)
    if let replaced = replaced {
      clear(replaced)
    }
    return [oldKey, state.key]
  }

  // callers must hold the lock. The holders are kept, as the application may still have them
  // and the features may come back
  private func removeFeatures(except keep: [FeatureState]) -> Set<String> {
    let keepIds = Set(keep.map { $0.id })
    // one with the same key may be taking its place, which update decides
    let keepKeys = Set(keep.map { $0.key })
    var removed: Set<String> = []
    for (id, holder) in ids where !keepIds.contains(id) && !keepKeys.contains(holder.key) && holder.internalState != nil {
      removed.insert(holder.key)
      clear(holder)
    }
    return removed
  }

  // callers must hold the lock. Once the others are updated, those whose keys were taken by a renamed feature
  private func removeReplaced(by keep: [FeatureState]) -> Set<String> {
    let keepIds = Set(keep.map { $0.id })
    var removed: Set<String> = []
    for (id, holder) in ids where !keepIds.contains(id) && features[holder.key] !== holder {
      removed.insert(holder.key)
      clear(holder)
    }
    return removed
  }

  // used to expose the external API
  func feature(_ key: String) -> RepositoryFeatureState {
    feat(key)
  }
}
