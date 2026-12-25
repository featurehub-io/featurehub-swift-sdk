import Foundation

internal class FeatureStateHolder: RepositoryFeatureState {
  // the repository writes the state from the edge service's task while the application
  // reads it from its own threads, so the mutable state below is guarded
  private let stateLock = NSRecursiveLock()
  private var _key: String
  private var _internalState: FeatureState?
  let repo: InternalFeatureRepository
  let parentState: FeatureStateHolder?
  let clientContext: InternalContext?
  private let listeners: Listeners<Void>
  // others the application was given for the key this feature now has, which are to be the same as this one
  private var followers: [FeatureStateHolder] = []

  public init(key: String, repo: InternalFeatureRepository,
              featureState: FeatureState? = nil,
              parentState: FeatureStateHolder? = nil,
              clientContext: InternalContext? = nil,
              events: DispatchQueue = .global()) {
    listeners = Listeners(events)
    _key = key
    self.repo = repo
    self.parentState = parentState
    self.clientContext = clientContext
    _internalState = nil

    if featureState != nil {
      setFeatureState(featureState)
    }
  }

  // the state as it was last set by the repository
  var internalState: FeatureState? {
    get {
      stateLock.lock()
      defer { stateLock.unlock() }
      return _internalState
    }
  }

  var key: String {
    get { // we always walk up the tree to get the key in case it changed
      if let ps = parentState { // don't hold our lock while we walk the tree
        return ps.key
      }

      stateLock.lock()
      defer { stateLock.unlock() }
      return _key
    }
  }

  // the state can be replaced by the repository at any time, so each getter below takes a
  // single snapshot of it rather than reading it more than once. A holder made by withContext
  // has no state of its own, so it is always the state of the top of the tree.
  private var existingState: FeatureState? {
    get {
      // we don't check used() here even though it might be logical as it creates a stack overflow
      topFeatureState().internalState
    }
  }

  var exists: Bool {
    get {
      existingState != nil
    }
  }

  var locked: Bool {
    get {
      existingState?.l ?? false
    }
  }

  var id: UUID? {
    get {
      existingState?.id
    }
  }

  var featureType: FeatureValueType? {
    get {
      existingState?.type
    }
  }

  var version: Int64 {
    get {
      if let fs = existingState {
        return fs.version ?? -1
      }

      return -1
    }
  }

  var string: String? {
    get {
      getValue(FeatureValueType.string) as? String? ?? nil
    }
  }

  var number: Double? {
    get {
      getValue(FeatureValueType.number).flatMap { InterceptorValue($0).cast(.number) as? Double }
    }
  }

  var json: String? {
    get {
      getValue(FeatureValueType.json) as? String? ?? nil
    }
  }

  var flag: Bool? {
    get {
      getValue(FeatureValueType.boolean) as? Bool? ?? nil
    }
  }

  var enabled: Bool {
    get {
      flag == true
    }
  }

  var hasValue: Bool {
    get {
      if let fs = existingState {
        return getValue(fs.type) != nil
      }

      return false
    }
  }

  var featureState: FeatureState? {
    get {
      topFeatureState().internalState
    }
  }

  func withContext(ctx: InternalContext) -> FeatureStateHolder {
    FeatureStateHolder(key: key, repo: repo, featureState: nil, parentState: self, clientContext: ctx)
  }

  func setFeatureState(_ state: FeatureState?) {
    stateLock.lock()
    defer { stateLock.unlock() }

    let old = _internalState
    _internalState = state
    if let k = state?.key {
      _key = k
    }

    // the id is part of what a percentage is worked out from
    let rollsOut = !(state?.strategies ?? []).isEmpty
    if old?.value != state?.value || old?.l != state?.l || old?.type != state?.type || old?.strategies != state?.strategies
        || (old == nil) != (state == nil) || (rollsOut && old?.featureId != state?.featureId) {
      listeners.send(())
    }
    followers.forEach { $0.setFeatureState(state) }
  }

  /// from the next time this is set, the other one is whatever this is
  func addFollower(_ other: FeatureStateHolder) {
    stateLock.lock()
    defer { stateLock.unlock() }
    followers.append(other)
  }

  func addListener(_ listener: @escaping (RepositoryFeatureState) -> Void) -> FeatureHubListener {
    // it is given this one, so its value is for the context it was asked for through
    topFeatureState().listeners.add({ listener(self) })
  }

  private func topFeatureState() -> FeatureStateHolder {
    if let ps = parentState {
      return ps.topFeatureState()
    }

    return self
  }

  private func getValue(_ type: FeatureValueType?) -> Any? {
    if type == nil {
      return nil
    }

    guard let state = existingState else {
      // the last request may have failed, and using a feature is all that makes a passive edge ask again
      used(key, nil, nil, type!)
      return nil
    }
    guard state.type == type else {
      return nil
    }

    let val: Any?
    if let intercepted = repo.findInterceptor(state.key, locked: state.l == true) {
      val = intercepted.cast(type!)
    } else if let context = clientContext, let strategies = state.strategies, !strategies.isEmpty,
              let applied = RolloutStrategies.apply(strategies, featureId: state.featureId, context: context.evaluationAttributes) {
      val = applied.value.flatMap { InterceptorValue($0).cast(type!) }
    } else {
      val = state.value?.unwrapped
    }

    used(state.key, state.id, val, type!)
    return val
  }

  private func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) {
    if clientContext != nil {
      Task.detached(operation: { // background this update
        await self.clientContext?.used(key, id, val, valueType)
      })
    }
  }

}
