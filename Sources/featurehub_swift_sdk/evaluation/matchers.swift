import AnyCodable
import Foundation

/// Judges one element of what the context supplied for a strategy's attribute.
internal enum StrategyMatcher {
  /// Nil if the element isn't of the attribute's type (it isn't a number, version, date...), which is
  /// as if the context had not supplied it. Otherwise whether it matches.
  static func match(_ supplied: AttributeValue, _ attribute: FeatureRolloutStrategyAttribute) -> Bool? {
    let values = (attribute.values ?? []).compactMap { AttributeValue(any: $0.value) }
    let conditional = attribute.conditional

    switch attribute.type {
    case .string:
      return string(supplied.text, conditional, values.map { $0.text })
    case .number:
      return supplied.strictNumber.map { number($0, conditional, values.compactMap { $0.strictNumber }) }
    case .semanticVersion:
      return SemVer(supplied.text).map { version($0, conditional, values.map { $0.text }) }
    case .date:
      return supplied.instant.map { string($0.date, conditional, values.map(dateValue)) }
    case .datetime:
      return supplied.instant.map { string($0.dateTime, conditional, values.map { $0.instant?.dateTime ?? $0.text }) }
    case .boolean:
      return supplied.strictBoolean.map { boolean($0, conditional, values.compactMap { $0.strictBoolean }) }
    case .ipAddress:
      return Netmask(supplied.text).map { ip($0, conditional, values.map { $0.text }) }
    }
  }

  // these should already be YYYY-MM-DD, so strings are left as they are
  private static func dateValue(_ value: AttributeValue) -> String {
    if case .date(let date) = value {
      return IsoDateTime(date).date
    }
    return value.text
  }

  // Swift's strings compare by canonical equivalence and Unicode order, where every other SDK compares
  // UTF-16 code units, so these all work on those
  private static func string(_ supplied: String, _ conditional: RolloutStrategyAttributeConditional, _ values: [String]) -> Bool {
    let text = Array(supplied.utf16)

    func any(_ test: ([UInt16]) -> Bool) -> Bool {
      values.contains { test(Array($0.utf16)) }
    }

    switch conditional {
    case .equals: return any { $0 == text }
    case .notEquals: return !any { $0 == text }
    case .startsWith: return any { text.starts(with: $0) }
    case .endsWith: return any { text.reversed().starts(with: $0.reversed()) }
    case .includes: return any { contains(text, $0) }
    case .excludes: return !any { contains(text, $0) }
    case .greater: return any { $0.lexicographicallyPrecedes(text) }
    case .greaterEquals: return any { !text.lexicographicallyPrecedes($0) }
    case .less: return any { text.lexicographicallyPrecedes($0) }
    case .lessEquals: return any { !$0.lexicographicallyPrecedes(text) }
    case .regex: return values.contains { JavaScriptRegex.search($0, in: supplied) }
    }
  }

  private static func contains(_ text: [UInt16], _ part: [UInt16]) -> Bool {
    if part.isEmpty {
      return true
    }
    return text.count >= part.count && (0...(text.count - part.count)).contains { text[$0...].starts(with: part) }
  }

  private static func compare<T: Comparable>(_ supplied: T, _ conditional: RolloutStrategyAttributeConditional, _ values: [T]) -> Bool {
    switch conditional {
    case .equals: return values.contains { supplied == $0 }
    case .notEquals: return !values.contains { supplied == $0 }
    case .greater: return values.contains { supplied > $0 }
    case .greaterEquals: return values.contains { supplied >= $0 }
    case .less: return values.contains { supplied < $0 }
    case .lessEquals: return values.contains { supplied <= $0 }
    // these have no meaning unless the type gives them one
    case .includes, .excludes, .startsWith, .endsWith, .regex: return false
    }
  }

  private static func number(_ supplied: Double, _ conditional: RolloutStrategyAttributeConditional, _ values: [Double]) -> Bool {
    compare(supplied, conditional, values)
  }

  private static func version(_ supplied: SemVer, _ conditional: RolloutStrategyAttributeConditional, _ values: [String]) -> Bool {
    switch conditional {
    case .includes: return values.contains { SemVerRange($0)?.includes(supplied) == true }
    case .excludes: return !values.contains { SemVerRange($0)?.includes(supplied) == true }
    default: return compare(supplied, conditional, values.compactMap { SemVer($0) })
    }
  }

  private static func boolean(_ supplied: Bool, _ conditional: RolloutStrategyAttributeConditional, _ values: [Bool]) -> Bool {
    // only the first value counts, and without one even not equals doesn't match
    guard let value = values.first else {
      return false
    }
    switch conditional {
    case .equals: return supplied == value
    case .notEquals: return supplied != value
    default: return false
    }
  }

  private static func ip(_ supplied: Netmask, _ conditional: RolloutStrategyAttributeConditional, _ values: [String]) -> Bool {
    // a value that isn't a block means the strategy is wrong, so it never matches, unless an earlier
    // one has already settled it
    for value in values {
      guard let block = Netmask(value) else {
        return false
      }
      if block.contains(supplied) {
        return conditional == .equals || conditional == .includes
      }
    }
    return conditional == .notEquals || conditional == .excludes
  }
}
