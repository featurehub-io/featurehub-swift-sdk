import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// What became of a request to change a feature
public struct FeatureUpdateResult: Equatable {
  public enum Outcome: Equatable {
    /// the change was accepted, and is on its way to everyone using the feature
    case applied
    /// the feature is already like that
    case unchanged
    /// there was nothing to change, or the value isn't right for the feature's type
    case invalid
    /// the API key's service account isn't allowed to make the change
    case forbidden
    /// there is no such API key or feature
    case notFound
    /// the feature is locked, or it is a flag, which has to have a value
    case notPossible
    /// changes aren't being accepted at the moment
    case unavailable(retryAfter: TimeInterval?)
    /// anything else, including there being no answer
    case failed
  }

  public let outcome: Outcome
  /// nil if there was no answer
  public let statusCode: Int?

  public var success: Bool {
    outcome == .applied || outcome == .unchanged
  }
}

/// Changes features in FeatureHub, for tests and tools. It isn't part of evaluating features: the change
/// comes back to the application in the same way as anyone else's.
public final class FeatureUpdater {
  private let requests: EdgeRequests
  private let apiKey: String
  private let options: HTTPOptions
  private let client: HTTPClient
  private let timeout: TimeInterval

  public init(_ featurehubUrl: String, _ apiKey: String, headers: [String: String] = [:], timeout: TimeInterval = 3,
              sessionConfiguration: URLSessionConfiguration = .default) {
    requests = EdgeRequests(featurehubUrl)
    self.apiKey = apiKey
    options = HTTPOptions(headers: headers, sessionConfiguration: sessionConfiguration)
    client = HTTPClient(options)
    self.timeout = timeout
  }

  /// Sets the feature's value, and locks or unlocks it if `lock` is given. A JSON feature's value can be a
  /// dictionary or an array. A locked feature's value can only be changed if it is unlocked too.
  public func setValue(_ featureKey: String, _ value: Any, lock: Bool? = nil) async -> FeatureUpdateResult {
    var text: Any = value
    if value is [Any] || value is [String: Any] {
      guard JSONSerialization.isValidJSONObject(value), let json = try? JSONSerialization.data(withJSONObject: value) else {
        return FeatureUpdateResult(outcome: .invalid, statusCode: nil)
      }
      text = String(decoding: json, as: UTF8.self)
    }
    return await update(featureKey, ["value": text], lock)
  }

  /// Leaves the feature without a value, which a flag can't be
  public func clearValue(_ featureKey: String, lock: Bool? = nil) async -> FeatureUpdateResult {
    await update(featureKey, ["updateValue": true], lock)
  }

  public func setLock(_ featureKey: String, _ lock: Bool) async -> FeatureUpdateResult {
    await update(featureKey, [:], lock)
  }

  private func update(_ featureKey: String, _ change: [String: Any], _ lock: Bool?) async -> FeatureUpdateResult {
    var body = change
    body["lock"] = lock

    guard JSONSerialization.isValidJSONObject(body), let json = try? JSONSerialization.data(withJSONObject: body),
          let url = requests.update(apiKey: apiKey, featureKey: featureKey) else {
      return FeatureUpdateResult(outcome: .invalid, statusCode: nil)
    }

    var request = options.request(url, ["Content-Type": "application/json"])
    request.httpMethod = "PUT"
    request.httpBody = json
    request.timeoutInterval = timeout

    guard let reply = try? await client.send(request) else {
      return FeatureUpdateResult(outcome: .failed, statusCode: nil)
    }

    let status = reply.response.statusCode
    let outcome: FeatureUpdateResult.Outcome
    switch status {
    case 200, 201: outcome = .applied
    case 202: outcome = .unchanged
    case 400: outcome = .invalid
    case 403: outcome = .forbidden
    case 404: outcome = .notFound
    case 412: outcome = .notPossible
    case 503: outcome = .unavailable(retryAfter: FeatureUpdater.retryAfter(reply.response.value(forHTTPHeaderField: "Retry-After")))
    default: outcome = .failed
    }
    return FeatureUpdateResult(outcome: outcome, statusCode: status)
  }

  // a number of seconds, or the time to try again
  internal static func retryAfter(_ header: String?, now: Date = Date()) -> TimeInterval? {
    guard let header = header?.trimmingCharacters(in: .whitespaces) else {
      return nil
    }
    if let seconds = Int(header) {
      return seconds >= 0 ? TimeInterval(seconds) : nil
    }

    let format = DateFormatter()
    format.locale = Locale(identifier: "en_US_POSIX")
    format.timeZone = TimeZone(secondsFromGMT: 0)
    format.dateFormat = "EEE, dd MMM yyyy HH:mm:ss zzz"
    return format.date(from: header).map { max(0, $0.timeIntervalSince(now)) }
  }
}
