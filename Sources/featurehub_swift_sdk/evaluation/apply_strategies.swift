import AnyCodable
import Foundation

/// The result of applying a feature's rollout strategies to a context.
internal struct AppliedStrategy {
  let value: Any?
  let strategyId: String
  /// whether it was a percentage rollout that matched
  let split: Bool
}

internal extension AnyCodable {
  /// the value, or nil if it holds a null
  var unwrapped: Any? {
    if value is Void || value is NSNull {
      return nil
    }
    return value
  }
}

internal enum RolloutStrategies {
  /// the first of the strategies that matches the context, nil if none do
  static func apply(_ strategies: [FeatureRolloutStrategy], featureId: String, context: EvaluationAttributes) -> AppliedStrategy? {
    var percentage = 0
    // the bytes, as those are what is hashed and strings can be equal without having the same ones
    var percentageKey: [UInt8]?
    // percentage strategies follow on from each other, so this is how much is used up for each key
    var used: [[UInt8]: Int] = [:]
    let defaultKey = context.defaultPercentageKey

    // one with an attribute we don't know the meaning of can't match
    for strategy in strategies where strategy.unknownAttributes.isEmpty {
      let share = strategy.percentage ?? 0
      let hasAttributes = !(strategy.attributes ?? []).isEmpty
      let percentageAttributes = strategy.percentageAttributes ?? []

      if share == 0 {
        if hasAttributes && matches(strategy, context) {
          return AppliedStrategy(value: strategy.value?.unwrapped, strategyId: strategy.id, split: false)
        }
        continue
      }

      // without something to work out the percentage from, it is as if the strategy wasn't there
      guard !percentageAttributes.isEmpty || !(defaultKey ?? "").isEmpty else {
        continue
      }

      let text = percentageAttributes.isEmpty ? defaultKey! : context.percentageKey(percentageAttributes)
      let key = Array(text.utf8)
      if key != percentageKey {
        percentageKey = key
        percentage = rolloutPercentage(key: text, featureId: featureId)
      }

      if percentage <= (hasAttributes ? 0 : used[key, default: 0]) + share,
         !hasAttributes || matches(strategy, context) {
        return AppliedStrategy(value: strategy.value?.unwrapped, strategyId: strategy.id, split: true)
      }

      if !hasAttributes {
        used[key, default: 0] += share
      }
    }

    return nil
  }

  private static func matches(_ strategy: FeatureRolloutStrategy, _ context: EvaluationAttributes) -> Bool {
    (strategy.attributes ?? []).allSatisfy { matches($0, context) }
  }

  private static func matches(_ attribute: FeatureRolloutStrategyAttribute, _ context: EvaluationAttributes) -> Bool {
    var supplied = context[attribute.fieldName]?.values

    if supplied == nil || (supplied!.isEmpty && attribute.fieldName.lowercased() == "now") {
      switch attribute.type {
      case .date, .datetime: supplied = [.date(Date())]
      default: break
      }
    }

    let results = (supplied ?? []).compactMap { StrategyMatcher.match($0, attribute) }
    if results.isEmpty {
      return false
    }

    // to exclude a user none of their values may be excluded, otherwise it takes only one to match
    switch attribute.conditional {
    case .notEquals, .excludes: return results.allSatisfy { $0 }
    default: return results.contains(true)
    }
  }
}
