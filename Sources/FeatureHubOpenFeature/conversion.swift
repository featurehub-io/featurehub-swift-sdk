import Foundation
import OpenFeature
@_spi(FeatureHub) import featurehub_swift_sdk

internal extension Value {
  /// the value as FeatureHub's context and usage plugins take it
  var plain: Any? {
    switch self {
    case .boolean(let v): return v
    case .string(let v): return v
    case .integer(let v): return v
    case .double(let v): return v
    case .date(let v): return v
    case .list(let v): return v.map { $0.plain }
    case .structure(let v): return v.mapValues { $0.plain }
    case .null: return nil
    }
  }

  init(json: Any?) {
    switch json {
    case nil, is NSNull: self = .null
    case let v as [String: Any?]: self = .structure(v.mapValues { Value(json: $0) })
    case let v as [Any?]: self = .list(v.map { Value(json: $0) })
    default:
      switch json.flatMap({ AttributeValue(any: $0) }) {
      case .string(let v): self = .string(v)
      case .integer(let v): self = .integer(v)
      case .number(let v): self = .double(v)
      case .boolean(let v): self = .boolean(v)
      case .date(let v): self = .date(v)
      case nil: self = .null
      }
    }
  }
}

internal extension EvaluationAttributes {
  init(openFeature context: EvaluationContext?) throws {
    guard let context = context else {
      self.init()
      return
    }
    var values = context.asMap().mapValues { $0.plain }
    if !context.getTargetingKey().isEmpty {
      values["targetingKey"] = context.getTargetingKey()
    }
    try self.init(values)
  }
}

/// How a FeatureHub feature becomes one of OpenFeature's types. They throw if it can't be.
internal struct FlagKind<T> {
  let type: FeatureValueType
  let convert: (Any) throws -> T
}

internal enum FlagKinds {
  static let boolean = FlagKind<Bool>(type: .boolean) { value in
    switch AttributeValue(any: value) {
    case .boolean(let v): return v
    case .string("true"): return true
    case .string("false"): return false
    default: throw OpenFeatureError.typeMismatchError
    }
  }

  static let string = FlagKind<String>(type: .string) { value in
    switch AttributeValue(any: value) {
    case nil, .date: throw OpenFeatureError.typeMismatchError
    case .some(let v): return v.text
    }
  }

  static let integer = FlagKind<Int64>(type: .number) { value in
    let attribute = AttributeValue(any: value)
    // not by way of a double, which can't hold all of them
    if case .integer(let v) = attribute { return v }
    if case .string(let text) = attribute, attribute?.strictNumber != nil, let v = Int64(text) { return v }
    guard let whole = attribute?.strictNumber.flatMap({ Int64(exactly: $0) }) else {
      throw OpenFeatureError.typeMismatchError
    }
    return whole
  }

  static let double = FlagKind<Double>(type: .number) { value in
    guard let number = AttributeValue(any: value)?.strictNumber else {
      throw OpenFeatureError.typeMismatchError
    }
    return number
  }

  static let object = FlagKind<Value>(type: .json) { value in
    var json = value
    if let text = value as? String {
      do {
        json = try JSONSerialization.jsonObject(with: Data(text.utf8), options: .fragmentsAllowed)
      } catch {
        throw OpenFeatureError.parseError(message: "the feature's value isn't valid JSON")
      }
    }
    guard case .structure(let fields) = Value(json: json) else {
      throw OpenFeatureError.typeMismatchError
    }
    return .structure(fields)
  }
}
