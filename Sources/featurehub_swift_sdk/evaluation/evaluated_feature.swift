import AnyCodable
import Foundation

/// What a feature is for a context
@_spi(FeatureHub) public struct EvaluatedFeature {
  /// nil if the feature doesn't exist
  public let state: FeatureState?
  public let value: Any?
  /// the strategy that supplied the value, whether it was evaluated here or by the server
  public let strategyId: String?
  /// it was a percentage rollout, evaluated here, that supplied the value
  public let split: Bool
}

/// A feature and whose it is, from the same moment. Asked for separately, another context's features could
/// arrive in between.
@_spi(FeatureHub) public struct HeldFeature {
  /// nil if the feature doesn't exist
  public let state: FeatureState?
  /// the x-featurehub header of the context it is for, nil if there are no features or they are evaluated here
  public let header: String?
  public let readiness: Readiness
}

internal extension Repository {
  func evaluate(_ key: String, _ state: FeatureState?, _ context: EvaluationAttributes) -> EvaluatedFeature {
    guard let state = state else {
      return EvaluatedFeature(state: nil, value: nil, strategyId: nil, split: false)
    }

    if let intercepted = findInterceptor(key, locked: state.l == true) {
      return EvaluatedFeature(state: state, value: intercepted.val, strategyId: nil, split: false)
    }

    let strategies = state.strategies ?? []
    if strategies.isEmpty {
      return EvaluatedFeature(state: state, value: state.value?.unwrapped, strategyId: state.v, split: false)
    }

    if let applied = RolloutStrategies.apply(strategies, featureId: state.featureId, context: context) {
      return EvaluatedFeature(state: state, value: applied.value, strategyId: applied.strategyId, split: applied.split)
    }

    return EvaluatedFeature(state: state, value: state.value?.unwrapped, strategyId: nil, split: false)
  }
}

// for the OpenFeature provider, which evaluates each flag for whatever context it is given
@_spi(FeatureHub) public extension EdgeFeatureHubConfig {
  func evaluate(_ key: String, _ attributes: EvaluationAttributes) -> EvaluatedFeature {
    repo.evaluate(key, repo.state(key), attributes)
  }

  func held(_ key: String) -> HeldFeature {
    if !clientEval, let context = newContext() as? ServerEvalFeatureContext {
      return context.held(key, repo)
    }
    let held = repo.held(key)
    return HeldFeature(state: held.state, header: nil, readiness: held.readiness)
  }

  func evaluate(_ key: String, _ held: HeldFeature, _ attributes: EvaluationAttributes) -> EvaluatedFeature {
    repo.evaluate(key, held.state, attributes)
  }

  var featureStates: [FeatureState] {
    repo.featureStates
  }

  /// Starts getting features, and if they are evaluated by the server, for this context. There is something to
  /// wait for if a request is needed, but it can take as long as the server does. It throws if it is another user's
  /// context, which changes nothing.
  @discardableResult
  func changeContext(_ attributes: EvaluationAttributes) throws -> Task<Void, Never>? {
    if clientEval { // the context makes no difference, but this is the application asking again
      polling?.askAgainIfGivenUp()
    }
    guard let context = newContext() as? ServerEvalFeatureContext else {
      return nil
    }
    return try context.queueContextChange(to: attributes.text)
  }

  /// Whether this is the context of someone other than the one user this config is for. One whose features are
  /// evaluated here can have any number.
  func isAnotherUser(_ attributes: EvaluationAttributes) -> Bool {
    !clientEval && (newContext() as? ServerEvalFeatureContext)?.isAnotherUser(attributes.text) == true
  }

  /// throws if it is another user's context
  func checkUser(_ attributes: EvaluationAttributes) throws {
    if isAnotherUser(attributes) {
      throw AnotherUserError()
    }
  }

  /// Closes it at once, except for its connection and stores, which what this returns does. Call that with nothing
  /// locked, as they can be the application's own.
  func startClosing() -> () -> Void {
    markClosed()
  }

  /// it has been closed, so there will be no more features
  var isClosed: Bool {
    closedForGood
  }

  /// The last request for features failed, and as they are only polled for once nothing will ask again
  var hasGivenUp: Bool {
    polling?.hasGivenUp ?? false
  }

  /// called when the readiness, the connection or the features have changed, even while an application's listener is busy
  func onChange(_ listener: @escaping () -> Void) -> FeatureHubListener {
    repo.addOwnListener(listener)
  }

  /// called each time `hasGivenUp` becomes true
  func onGivenUp(_ listener: @escaping () -> Void) {
    polling?.onGivenUp = listener
  }

  /// Asks for the features again each time that is due, until it is cancelled. When polling passively only using a
  /// feature does so, and something that is waiting for them may be all there is.
  func askAgainWhileWaiting() -> Task<Void, Never>? {
    guard let polling = polling else {
      return nil
    }
    return Task {
      while !Task.isCancelled, let wait = polling.timeUntilAskingAgain {
        try? await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000))
        if !Task.isCancelled {
          await polling.pollIfStarted()
        }
      }
    }
  }

  /// the x-featurehub header (which can be empty) of the context the features are for, nil if there are none.
  /// Only for features that are evaluated by the server.
  var featuresHeader: String? {
    (newContext() as? ServerEvalFeatureContext)?.featuresHeader
  }

  /// a feature is being used, so see if they need to be asked for again
  func refreshIfStale() {
    let edge = getEdge()
    Task { await edge.poll() }
  }

  func recordUsage(_ name: String, attributes: EvaluationAttributes, params: [String: Any]) {
    _usage.record(name, attributes, params)
  }
}
