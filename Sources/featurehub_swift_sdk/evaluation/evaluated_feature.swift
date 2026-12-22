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

internal extension Repository {
  func evaluate(_ key: String, _ context: EvaluationAttributes) -> EvaluatedFeature {
    guard let state = state(key) else {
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
    repo.evaluate(key, attributes)
  }

  var featureStates: [FeatureState] {
    repo.featureStates
  }

  /// starts getting features, and if they are evaluated by the server, for this context. There is something to
  /// wait for if a request is needed, but it can take as long as the server does.
  @discardableResult
  func changeContext(_ attributes: EvaluationAttributes) -> Task<Void, Never>? {
    guard let context = newContext() as? ServerEvalFeatureContext else {
      return nil
    }
    context.replaceAttributes(attributes.text)
    return context.queueContextChange()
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
