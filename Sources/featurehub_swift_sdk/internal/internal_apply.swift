import AnyCodable
import Foundation

public class AppliedValue {
  let matched: Bool
  let value: Any?

  public init(_ matched: Bool, _ value: Any?) {
    self.matched = matched
    self.value = value
  }
}

/// the value an interceptor gives a feature. Nil is no value, and a string is converted to the type the
/// feature has.
public class InterceptorValue {
  let val: Any?

  public init(_ val: Any?) {
    self.val = val
  }

  func cast(_ expectedType: FeatureValueType) -> Any? {
    guard let val = val else {
      return nil
    }

    let attribute = AttributeValue(any: val)

    switch expectedType {
    case .boolean:
      switch attribute {
      case .boolean(let value): return value
      case .string(let value): return value.lowercased() == "true"
      default: return false
      }
    case .string, .json:
      return attribute?.text ?? String(describing: val)
    case .number:
      switch attribute {
      case .integer(let value): return Double(value)
      case .number(let value): return value
      case .string(let value): return Double(value)
      default: return nil
      }
    }
  }

  func toString(_ expectedType: FeatureValueType) -> String? {
    switch cast(expectedType) {
    case nil: return nil
    case let value as Bool: return value ? "true" : "false"
    case let value as Double: return String(value)
    case let value?: return value as? String
    }
  }
}
