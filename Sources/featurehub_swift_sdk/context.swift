import Foundation


public protocol ClientContext {
  @discardableResult
  func user(_ value: String) -> ClientContext
  @discardableResult
  func session(_ value: String) -> ClientContext
  @discardableResult
  func country(_ value: StrategyAttributeCountryName) -> ClientContext
  @discardableResult
  func device(_ value: StrategyAttributeDeviceName) -> ClientContext
  @discardableResult
  func platform(_ value: StrategyAttributePlatformName) -> ClientContext
  @discardableResult
  func version(_ value: String) -> ClientContext
  @discardableResult
  func attribute(_ key: String, _ value: String) -> ClientContext
  @discardableResult
  func attributes(_ key: String, _ value: [String]) -> ClientContext
  @discardableResult
  func clear() -> ClientContext

  func attr(_ key: String) -> [String]?

  func feature(_ key: String) -> RepositoryFeatureState
  func enabled(_ key: String) -> Bool
  func hasValue(_ key: String) -> Bool
  func number(_ key: String) -> Double?
  func string(_ key: String) -> String?
  func json(_ key: String) -> String?
  func flag(_ key: String) -> Bool?
  func exists(_ key: String) -> Bool?
  var readiness: Readiness { get }

  /// Uses the context as it is now. With a server evaluated key this asks for its features and waits for them, for
  /// up to 30 seconds. That they haven't arrived isn't an error: see `readiness`.
  /// - Throws: `AnotherUserError` if the key is server evaluated and this is another user's context. Nothing is asked
  ///   for, and the context goes back to what it was.
  @discardableResult
  func build() async throws -> ClientContext
}

public class BaseClientContext : ClientContext {
  let repo: FeatureRepository
  // the application sets attributes from whatever thread it likes while they are read when the
  // context is built (often from the background task start() kicks off), so they are guarded
  private let attributesLock = NSRecursiveLock()
  private var _attributes: [String: [String]] = [:]

  public init(_ repo: FeatureRepository) {
    self.repo = repo
  }

  /// a snapshot of the attributes as they are now
  internal var attributes: [String: [String]] {
    get {
      attributesLock.lock()
      defer { attributesLock.unlock() }
      return _attributes
    }
  }

  internal func replaceAttributes(_ attributes: [String: [String]]) {
    attributesLock.synchronized { _attributes = attributes }
  }

  internal var evaluationAttributes: EvaluationAttributes {
    EvaluationAttributes(attributes)
  }

  private func setAttribute(_ key: String, _ value: [String]) -> ClientContext {
    attributesLock.lock()
    defer { attributesLock.unlock() }
    _attributes[key] = value
    return self
  }

  @discardableResult
  public func user(_ value: String) -> ClientContext {
    setAttribute(ContextKeys.userKey.rawValue, [value])
  }

  @discardableResult
  public func session(_ value: String) -> ClientContext {
    setAttribute(ContextKeys.session.rawValue, [value])
  }

  @discardableResult
  public func country(_ value: StrategyAttributeCountryName) -> ClientContext {
    setAttribute(ContextKeys.country.rawValue, [value.rawValue])
  }

  @discardableResult
  public func device(_ value: StrategyAttributeDeviceName) -> ClientContext {
    setAttribute(ContextKeys.device.rawValue, [value.rawValue])
  }

  @discardableResult
  public func platform(_ value: StrategyAttributePlatformName) -> ClientContext {
    setAttribute(ContextKeys.platform.rawValue, [value.rawValue])
  }

  @discardableResult
  public func version(_ value: String) -> ClientContext {
    setAttribute(ContextKeys.version.rawValue, [value])
  }

  /// lets you easily set a single value for an attribute
  @discardableResult
  public func attribute(_ key: String, _ value: String) -> ClientContext {
    setAttribute(key, [value])
  }

  /// lets you set an array of values for an attribute
  @discardableResult
  public func attributes(_ key: String, _ value: [String]) -> ClientContext {
    setAttribute(key, value)
  }

  @discardableResult
  public func clear() -> ClientContext {
    attributesLock.lock()
    defer { attributesLock.unlock() }
    _attributes.removeAll()
    return self
  }

  public func attr(_ key: String) -> [String]? {
    attributes[key]
  }

  public func feature(_ key: String) -> RepositoryFeatureState {
    repo.feature(key)
  }

  public func enabled(_ key: String) -> Bool {
    feature(key).enabled
  }

  public func hasValue(_ key: String) -> Bool {
    feature(key).hasValue
  }

  public func number(_ key: String) -> Double? {
    feature(key).number
  }

  public func string(_ key: String) -> String? {
    feature(key).string
  }

  public func json(_ key: String) -> String? {
    feature(key).json
  }

  public func flag(_ key: String) -> Bool? {
    feature(key).flag
  }

  public func exists(_ key: String) -> Bool? {
    feature(key).exists
  }

  public var readiness: Readiness { get { repo.readiness }}

  @discardableResult
  public func build() async throws -> ClientContext {
    self
  }

  /// used: interval function for use by features to indicate they are  being evaluated
  /// so theh cache can expire. Also to be used for analytics.
  func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) async {
  }
}
