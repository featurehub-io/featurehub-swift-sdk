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
  private var _readinessChanges = 0
  private var interceptors: [ValueInterceptor] = []
  private var _hadInitialFeatures: Bool = false
  private var _connectionFailed = false
  private var _environmentStale = false
  // whether the features are the ones for the context as it is now
  private var _forContext = false
  // the context has changed, and there hasn't been a full set of its features yet
  private var _newContext = false
  // FeatureHub, not only a store, has given us a full set of features for the context
  private var _hadHubFeatures = false
  private var _contexts = 0

  // listeners are told from here, so events are sent while holding the lock to keep them in order
  private let events: DispatchQueue
  private let readinessListeners: Listeners<Readiness>
  private let connectionListeners: Listeners<ConnectionEvent>
  private let changeListeners: Listeners<Set<String>>
  private let rawListeners: Listeners<RawFeatureUpdate>
  // the SDK's own, which have a queue to themselves as an application's listener can hold up the other one
  private let ownListeners = Listeners<Void>(DispatchQueue(label: "io.featurehub.changes"))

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

      logger.trace("feature \(loggable(key)) doesnt exist, creating")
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
      _readinessChanges += 1
      readinessListeners.send(readiness, while: untilReadinessChanges())
      ownListeners.send(())
    }
  }

  // callers must hold the lock. If it has changed again, there is a later event which says how it is now
  private func untilReadinessChanges() -> () -> Bool {
    let changes = _readinessChanges
    return { [weak self] in
      self.map { repo in repo.lock.synchronized { repo._readinessChanges == changes } } ?? true
    }
  }

  /// false from when the context changes until its features arrive, and before there are any
  var featuresAreForContext: Bool {
    lock.synchronized { _forContext }
  }

  /// what we have for the context is only a store's, and the connection could still bring its own
  var onlyHasStoredFeatures: Bool {
    lock.synchronized { _forContext && !_hadHubFeatures && !_connectionFailed && !_environmentStale }
  }

  func contextChanging() {
    lock.synchronized {
      _contexts += 1
      if _contexts == 1 && !_hadHubFeatures {
        // it is the first there has been, so whatever a store gave us is taken to be for it
        return
      }
      _forContext = false
      _newContext = true
      _hadHubFeatures = false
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
      ownListeners.send(())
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
      ownListeners.send(())
    }
  }

  // MARK: listeners

  func addReadinessListener(_ listener: @escaping (Readiness) -> Void) -> FeatureHubListener {
    lock.synchronized { readinessListeners.add(listener, current: [_ready], while: untilReadinessChanges()) }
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

  /// For the SDK itself. Told that the readiness, the connection or the features have changed, but not how, and however
  /// long an application's listeners take.
  func addOwnListener(_ listener: @escaping () -> Void) -> FeatureHubListener {
    ownListeners.add(listener)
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
    logger.trace("received \(features.count) features")
    let valid = features.filter { $0.isValid }

    lock.synchronized {
      rawListeners.send(.features(valid, source: source))

      let hub = !FeatureSource.isStore(source)
      let changed = apply(plan(features: valid, hub: hub))
      if !changed.isEmpty {
        changeListeners.send(changed)
        ownListeners.send(())
      }

      _hadInitialFeatures = true
      _hadHubFeatures = _hadHubFeatures || hub
      _forContext = true
      _newContext = false
      if _ready != .failed {
        // once the connection has gone nothing will keep these up to date
        setReadiness(_connectionFailed || _environmentStale ? .stalled : .ready)
      }
    }
  }

  func receive(feature: FeatureState, source: String) {
    guard feature.isValid else {
      logger.warning("ignoring feature \(loggable(feature.key)), it has no version or type")
      return
    }

    lock.synchronized {
      rawListeners.send(.feature(feature, source: source))
      if ignoresSingleUpdates {
        return
      }
      let changed = outOfDate(feature, hub: !FeatureSource.isStore(source)) ? [] : apply(plan(feature: feature))
      if !changed.isEmpty {
        changeListeners.send(changed)
        ownListeners.send(())
      }
    }
  }

  func receive(deleted feature: FeatureState, source: String) {
    lock.synchronized {
      rawListeners.send(.deleted(feature, source: source))
      if ignoresSingleUpdates {
        return
      }
      if let holder = holder(of: feature), holder.internalState != nil {
        let key = holder.key
        clear(holder)
        changeListeners.send([key])
        ownListeners.send(())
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

  // callers must hold the lock. The features held are the previous context's until all of the new one's arrive,
  // and one of the new ones among them would be a mixture that is right for neither.
  private var ignoresSingleUpdates: Bool {
    _newContext && _hadInitialFeatures
  }

  // callers must hold the lock. A feature can be renamed, or change its type, without having a new version. Once
  // FeatureHub has told us how things are, a store that says otherwise has yet to hear.
  private func outOfDate(_ feature: FeatureState, hub: Bool) -> Bool {
    guard !hub, _hadHubFeatures, let held = ids[feature.id]?.internalState else {
      return false
    }
    return held.version == feature.version && held.type != feature.type || hasOldKey(feature, hub: hub)
  }

  // callers must hold the lock
  private func hasOldKey(_ feature: FeatureState, hub: Bool) -> Bool {
    guard !hub, _hadHubFeatures, let held = ids[feature.id]?.internalState else {
      return false
    }
    return held.key != feature.key && (held.version ?? 0) >= (feature.version ?? 0)
  }

  // several environments can each have a feature with the same key, and if we used them all each would
  // replace the other every time we polled. A store has only one environment, and adds what is new to the end.
  private func oneOfEachKey(_ features: [FeatureState], hub: Bool) -> [FeatureState] {
    var chosen: [String: Int] = [:]
    for (index, feature) in features.enumerated() {
      if !hub || chosen[feature.key].map({ (features[$0].version ?? -1) <= (feature.version ?? 0) }) ?? true {
        chosen[feature.key] = index
      }
    }
    // and a feature only has one key
    let byId = Dictionary(chosen.values.map { (features[$0].id, $0) }) { max($0, $1) }
    return byId.values.sorted().map { features[$0] }
  }

  /// What is to be done with some features, decided before any of it is, as what happens to one can depend on
  /// where the others go
  private struct Plan {
    var updates: [FeatureState]
    var removals: [FeatureStateHolder] = []
  }

  // callers must hold the lock
  private func plan(feature: FeatureState) -> Plan {
    let held = ids[feature.id]?.internalState
    return Plan(updates: (held?.version ?? -1) > (feature.version ?? 0) ? [] : withoutTakenKeys([feature]))
  }

  // callers must hold the lock. These are all of the features there are.
  private func plan(features: [FeatureState], hub: Bool) -> Plan {
    // a copy from before a rename mustn't be chosen over whatever has that key now
    let renamed = features.filter { hasOldKey($0, hub: hub) }
    let all = oneOfEachKey(features.filter { !hasOldKey($0, hub: hub) }, hub: hub)
    // FeatureHub's set is how things are now, and the first for a new context has nothing to be compared with
    let trusted = hub || _newContext

    let renamedIds = Set(renamed.map { $0.id })
    // a feature that keeps the key it was renamed to does so whatever else the store has there
    let keptKeys = Set(renamedIds.compactMap { ids[$0]?.key })

    var updates = all.filter { feature in
      if outOfDate(feature, hub: hub) || (keptKeys.contains(feature.key) && ids[feature.id]?.key != feature.key) {
        return false
      }
      guard let held = ids[feature.id]?.internalState, !_newContext else {
        return true
      }
      return (held.version ?? -1) <= (feature.version ?? 0) || (hub && held.key != feature.key)
    }
    if !trusted {
      updates = withoutTakenKeys(updates)
    }

    let setIds = Set(all.map { $0.id }).union(features.filter { outOfDate($0, hub: hub) }.map { $0.id })
    // another feature with the same key may be taking its place, or have been refused it
    let setKeys = Set((all + renamed).map { $0.key })
    let removals = ids.filter { !setIds.contains($0.key) && !setKeys.contains($0.value.key) }.map { $0.value }
    return Plan(updates: updates, removals: removals)
  }

  // callers must hold the lock. A feature with the same key as another but a different id was made after the other
  // was deleted, or renamed to its key. Only FeatureHub's set shows which of them it is that still exists, so
  // otherwise it is the one with the higher version. A key that is given up by one of these is free, but one
  // that is refused its new key keeps its old one, which another of them may have wanted.
  private func withoutTakenKeys(_ features: [FeatureState]) -> [FeatureState] {
    var accepted = features
    while true {
      let moving = Set(accepted.filter { feature in ids[feature.id].map { $0.key != feature.key } ?? false }.map { $0.id })
      let allowed = accepted.filter { feature in
        guard let other = self.features[feature.key]?.internalState, other.id != feature.id, !moving.contains(other.id) else {
          return true
        }
        return (other.version ?? -1) <= (feature.version ?? 0)
      }
      if allowed.count == accepted.count {
        return accepted
      }
      accepted = allowed
    }
  }

  // callers must hold the lock. Returns the keys that changed. The holders of features that have gone are kept,
  // as the application may still have them and the features may come back.
  private func apply(_ plan: Plan) -> Set<String> {
    var changed: Set<String> = []
    for holder in plan.removals {
      changed.insert(holder.key)
      clear(holder)
    }

    // the renamed ones first, so that the keys they give up are free
    let renamed = plan.updates.filter { feature in ids[feature.id].map { $0.key != feature.key } ?? false }
    let renamedIds = Set(renamed.map { $0.id })
    for feature in renamed {
      changed.formUnion(rename(feature, others: renamedIds))
    }
    for feature in plan.updates where !renamedIds.contains(feature.id) {
      changed.formUnion(update(feature))
    }
    return changed
  }

  // callers must hold the lock
  private func rename(_ state: FeatureState, others: Set<UUID>) -> Set<String> {
    guard let holder = ids[state.id] else {
      return []
    }
    let oldKey = holder.key
    let current = features[state.key]

    // another feature may have taken the old key since
    if features[oldKey] === holder {
      features.removeValue(forKey: oldKey)
    }
    features[state.key] = holder

    if let current = current, current !== holder {
      if current.internalState == nil {
        // the application may have asked for the new key before there was a feature with it
        holder.addFollower(current)
      } else if let id = current.internalState?.id, !others.contains(id) {
        // it is replaced, unless it is renamed too and is about to be dealt with itself
        holder.setFeatureState(state)
        clear(current)
        return [oldKey, state.key]
      }
    }
    holder.setFeatureState(state)
    return [oldKey, state.key]
  }

  // callers must hold the lock. One that is new, or has the key it had before
  private func update(_ state: FeatureState) -> Set<String> {
    let holder = feat(state.key)
    if let held = holder.internalState {
      // a server evaluated feature can change its value without changing its version, and one from a store may not
      // be quite the same as FeatureHub's
      if held.version == state.version && held.value == state.value && held.v == state.v && (held.l ?? false) == (state.l ?? false)
          && held.featureId == state.featureId && held.type == state.type && (held.strategies ?? []) == (state.strategies ?? []) {
        return []
      }
      if held.id != state.id {
        ids.removeValue(forKey: held.id)
      }
    }

    ids[state.id] = holder // so we can find it again if its key is renamed
    holder.setFeatureState(state)
    return [state.key]
  }

  // used to expose the external API
  func feature(_ key: String) -> RepositoryFeatureState {
    feat(key)
  }
}
