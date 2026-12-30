import AnyCodable
import Foundation

/// The context holds something FeatureHub can't use as an attribute: an object, or a list holding one.
public struct InvalidContextError: Error, LocalizedError, Equatable {
  public let key: String

  public var errorDescription: String? {
    "Context attribute '\(key)' must be a string, number, boolean or date, or a list of those"
  }
}

/// The attributes features are evaluated for.
public struct EvaluationAttributes: Equatable {
  /// what is held for one attribute: a value, or a list of them
  public struct Attribute: Equatable {
    public let values: [AttributeValue]
    public let isList: Bool

    var joined: String {
      values.map { $0.text }.joined(separator: ",")
    }
  }

  private var attributes: [String: Attribute] = [:]

  public init() {
  }

  /// the attributes of a `ClientContext`, whose values are always lists
  internal init(_ context: [String: [String]]) {
    attributes = context.mapValues { Attribute(values: $0.map { .string($0) }, isList: $0.count != 1) }
  }

  /// Maps a general purpose context, such as OpenFeature's, onto FeatureHub's attributes.
  ///
  /// `targetingKey` (or `userkey`) is the user key, and the other names FeatureHub knows (session,
  /// country, device, platform and version) are recognised in any case. Everything else is an attribute
  /// with the name it has. Values that are nil are left out.
  public init(_ context: [String: Any?]) throws {
    // so that which one wins doesn't depend on the dictionary's order when there are several
    for key in context.keys.sorted() {
      guard let value = context[key] ?? nil, !(value is NSNull) else {
        continue
      }

      let attribute: Attribute
      if let single = AttributeValue(any: value) {
        attribute = Attribute(values: [single], isList: false)
      } else if let list = (value as? AnyCodable)?.value as? [Any?] ?? value as? [Any?] {
        attribute = Attribute(values: try list.compactMap { entry in
          guard let entry = entry, !(entry is NSNull) else {
            return nil
          }
          guard let value = AttributeValue(any: entry) else {
            throw InvalidContextError(key: key)
          }
          return value
        }, isList: true)
      } else {
        throw InvalidContextError(key: key)
      }

      let lower = key.lowercased()
      if lower == "targetingkey" || lower == ContextKeys.userKey.rawValue {
        if lower == "targetingkey" || attributes[ContextKeys.userKey.rawValue] == nil {
          attributes[ContextKeys.userKey.rawValue] = Attribute(values: [.string(attribute.joined)], isList: false)
        }
      } else {
        attributes[StrategyAttributeWellKnownNames(rawValue: lower) == nil ? key : lower] = attribute
      }
    }
  }

  public subscript(_ name: String) -> Attribute? {
    attributes[name]
  }

  public var names: [String] {
    attributes.keys.sorted()
  }

  public var isEmpty: Bool {
    attributes.isEmpty
  }

  /// each attribute as it is sent
  public var text: [String: [String]] {
    attributes.mapValues { $0.values.map { $0.text } }
  }

  /// The x-featurehub header. It is hashed into the contextSha that caches in front of FeatureHub use, so
  /// every SDK has to build exactly the same one. Nil if there are no attributes.
  public var header: String? {
    EvaluationAttributes.header(text)
  }

  static func header(_ attributes: [String: [String]]) -> String? {
    let header = attributes
      .filter { !$0.value.isEmpty }
      .map { "\(percentEncode($0.key))=\(percentEncode($0.value.joined(separator: ",")))" }
      .sorted()
      .joined(separator: ",")

    return header.isEmpty ? nil : header
  }

  /// the contextSha for a header, which is 0 if there isn't one
  static func contextSha(_ header: String?) -> String {
    guard let header = header, !header.isEmpty else {
      return "0"
    }
    return sha256(header)
  }

  var defaultPercentageKey: String? {
    (attributes[ContextKeys.session.rawValue] ?? attributes[ContextKeys.userKey.rawValue])?.joined
  }

  func percentageKey(_ names: [String]) -> String {
    names.map { name in
      guard let attribute = attributes[name], attribute.isList || attribute.values.first?.isTruthy == true else {
        return "<none>"
      }
      return attribute.joined
    }.joined(separator: "$")
  }
}

/// JavaScript's encodeURIComponent
internal func percentEncode(_ text: String) -> String {
  text.addingPercentEncoding(withAllowedCharacters: uriComponentCharacters) ?? text
}

private let uriComponentCharacters =
  CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.!~*'()")
