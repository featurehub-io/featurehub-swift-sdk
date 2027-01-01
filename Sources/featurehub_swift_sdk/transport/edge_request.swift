import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// The wire protocol the SDK speaks to FeatureHub Edge. It isn't the SDK's version, and is part of what
/// caches in front of Edge key on, so it only changes when the protocol does.
internal let edgeProtocolVersion = 2

/// A URL's parts, without its fragment. Caches key on the whole URL, so every SDK sends the query as it was
/// written, except that they all encode the same characters: the ones a query can't have.
internal struct URLParts {
  let base: String
  /// nil if there is no ?
  let query: String?

  init(_ url: String) {
    // a character can be several scalars, one of which is what we are looking for
    let parts = url.unicodeScalars.filter { !"\t\r\n".unicodeScalars.contains($0) }.prefix { $0 != "#" }
      .split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
      .map { String(String.UnicodeScalarView($0)) }
    base = parts.first ?? ""
    query = parts.count < 2 ? nil : URLParts.encodingInvalid(parts[1])
  }

  /// the parameters which have none of these names
  func parameters(without names: Set<String>) -> [String] {
    // strings which look the same are equal, but their encoded forms are only equal if they are the same
    let names = Set(names.map(percentEncode))
    return (query ?? "").split(separator: "&").map(String.init).filter { parameter in
      let name = String(parameter.prefix(while: { $0 != "=" }))
      let decoded = name.replacingOccurrences(of: "+", with: " ").removingPercentEncoding
      return !names.contains(percentEncode(decoded ?? name))
    }
  }

  /// nil if it isn't valid, which includes a host name with a % in it. That is most likely a mistyped password, and
  /// some systems would decode it and ask a DNS server for it.
  static func url(_ base: String, _ query: String?) -> URL? {
    hostName(base).contains("%") ? nil : URL(string: base + (query.map { "?\($0)" } ?? ""))
  }

  // with its port, but without the user, the password, or an IPv6 address, which can have a % before its zone.
  // Apple's systems take http:name, http:/name and even some backslashes for http://name, so it is what comes after
  // any number of either. With no scheme there have to be two, as otherwise it is only a path.
  private static func hostName(_ base: String) -> Substring.UnicodeScalarView {
    let scalars = base.unicodeScalars[...]
    guard let start = scalars.firstIndex(where: { "/\\:".unicodeScalars.contains($0) }) else {
      return scalars.prefix(0)
    }
    let rest = scalars[start...].dropFirst()
    guard scalars[start] == ":" || rest.first == "/" || rest.first == "\\" else {
      return scalars.prefix(0)
    }
    var host = rest.drop { $0 == "/" || $0 == "\\" || $0.value <= 0x20 }.prefix { $0 != "/" }
    if let at = host.lastIndex(of: "@") {
      host = host[host.index(after: at)...]
    }
    if host.first == "[", let end = host.firstIndex(of: "]") {
      host = host[end...]
    }
    return host
  }

  private static let valid =
    Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~!$()*+,;=:@/?&".utf8)
  private static let hex = Set("0123456789abcdefABCDEF".utf8)

  // the system would do this too, but it would also encode the % of everything that already was
  private static func encodingInvalid(_ query: String) -> String {
    let bytes = Array(query.utf8)
    return bytes.indices.map { index in
      let isEscape = bytes[index] == UInt8(ascii: "%") && index + 2 < bytes.count && hex.contains(bytes[index + 1]) && hex.contains(bytes[index + 2])
      return isEscape || valid.contains(bytes[index]) ? String(UnicodeScalar(bytes[index])) : String(format: "%%%02X", bytes[index])
    }.joined()
  }
}

/// JavaScript's encodeURIComponent, and the ' which a query can't have
internal func queryEncode(_ text: String) -> String {
  percentEncode(text).replacingOccurrences(of: "'", with: "%27")
}

/// The requests made to FeatureHub Edge. Caches key on the whole URL, so every SDK makes exactly the same
/// ones, and there is nothing in them that says which SDK is asking.
internal struct EdgeRequests {
  // the host without its query, a trailing slash or the /features it can be given with
  private let base: String
  // the host's own parameters, which go before ours
  private let hostParameters: [String]

  private static let ourParameters: Set<String> = ["apiKey", "contextSha", "sdk_version", "xfeaturehub"]

  init(_ host: String) {
    func withoutSlashes(_ text: String) -> String {
      String(text.reversed().drop(while: { $0 == "/" }).reversed())
    }

    let parts = URLParts(host)
    var base = withoutSlashes(parts.base)
    // in http://features it is the name of the server
    if base.hasSuffix("/features") && !base.hasSuffix("://features") {
      base = withoutSlashes(String(base.dropLast("/features".count)))
    }
    self.base = base
    hostParameters = parts.parameters(without: EdgeRequests.ourParameters)
  }

  /// where features are asked for, without what is being asked
  var featuresUrl: String {
    "\(base)/features" + (hostParameters.isEmpty ? "" : "?" + hostParameters.joined(separator: "&"))
  }

  private func url(_ path: String, _ parameters: [(String, String)]) -> URL? {
    let all = hostParameters + parameters.map { "\($0.0)=\(queryEncode($0.1))" }
    return URLParts.url("\(base)\(path)", all.isEmpty ? nil : all.joined(separator: "&"))
  }

  func poll(apiKeys: [String], contextSha: String) -> URL? {
    url("/features", apiKeys.map { ("apiKey", $0) } + [("contextSha", contextSha), ("sdk_version", "\(edgeProtocolVersion)")])
  }

  func stream(apiKey: String, contextSha: String) -> URL? {
    url("/features/\(apiKey)", [("contextSha", contextSha), ("sdk_version", "\(edgeProtocolVersion)")])
  }

  func update(apiKey: String, featureKey: String) -> URL? {
    url("/features/\(apiKey)/\(percentEncode(featureKey))", [])
  }
}

/// How requests are made, which is the same for every kind of connection
internal struct HTTPOptions {
  private static let protocolHeaders: Set<String> = ["x-featurehub", "if-none-match", "last-event-id"]

  /// the application's own headers
  var headers: [String: String]
  var sessionConfiguration: URLSessionConfiguration {
    didSet { sessionConfiguration = HTTPOptions.withoutProtocolHeaders(sessionConfiguration) }
  }

  init(headers: [String: String] = [:], sessionConfiguration: URLSessionConfiguration = .default) {
    self.headers = headers
    self.sessionConfiguration = HTTPOptions.withoutProtocolHeaders(sessionConfiguration)
  }

  // it adds its headers to every request which doesn't have them. The one we are given is the application's,
  // so is left as it is.
  private static func withoutProtocolHeaders(_ configuration: URLSessionConfiguration) -> URLSessionConfiguration {
    guard let headers = configuration.httpAdditionalHeaders, let copy = configuration.copy() as? URLSessionConfiguration else {
      return configuration
    }
    copy.httpAdditionalHeaders = headers.filter { !protocolHeaders.contains("\($0.key)".lowercased()) }
    return copy
  }

  /// a request with the application's headers, and then our own, which always win. An application can't
  /// send one of the protocol's headers even when we aren't, as it would be for the wrong features.
  func request(_ url: URL, _ ours: [String: String?] = [:]) -> URLRequest {
    var request = URLRequest(url: url)
    // the server says how long HTTP caches can keep the features, but we only ask when we want to know
    request.cachePolicy = .reloadIgnoringLocalCacheData

    // the generated client's global headers have always been sent
    for headers in [OpenAPIClientAPI.customHeaders, headers] {
      for (name, value) in headers where !HTTPOptions.protocolHeaders.contains(name.lowercased()) {
        request.setValue(value, forHTTPHeaderField: name)
      }
    }
    for case (let name, let value?) in ours {
      request.setValue(value, forHTTPHeaderField: name)
    }
    return request
  }
}

internal struct HTTPReply {
  let response: HTTPURLResponse
  let body: Data
}

/// makes a request, handing back whatever the status is. It only throws if there is no response.
internal final class HTTPClient {
  private let session: URLSession

  init(_ options: HTTPOptions) {
    session = URLSession(configuration: options.sessionConfiguration)
  }

  deinit {
    session.finishTasksAndInvalidate()
  }

  // URLSession's own async functions need a later OS than we do
  func send(_ request: URLRequest) async throws -> HTTPReply {
    let sending = Sending()
    return try await withTaskCancellationHandler {
      try await withCheckedThrowingContinuation { continuation in
        let started = sending.start {
          session.dataTask(with: request) { data, response, error in
            if let response = response as? HTTPURLResponse, error == nil {
              continuation.resume(returning: HTTPReply(response: response, body: data ?? Data()))
            } else {
              continuation.resume(throwing: error ?? URLError(.badServerResponse))
            }
          }
        }
        if !started {
          continuation.resume(throwing: CancellationError())
        }
      }
    } onCancel: {
      sending.cancel()
    }
  }

  /// a request that may be cancelled before it is made
  private final class Sending: @unchecked Sendable {
    private let lock = NSLock()
    private var task: URLSessionTask?
    private var cancelled = false

    /// false if it has been cancelled already. Its task isn't even created then, as one that is never resumed
    /// is never done, and would keep the session.
    func start(_ create: () -> URLSessionTask) -> Bool {
      lock.synchronized {
        if !cancelled {
          let task = create()
          self.task = task
          task.resume()
        }
        return !cancelled
      }
    }

    func cancel() {
      let task: URLSessionTask? = lock.synchronized {
        cancelled = true
        return self.task
      }
      task?.cancel()
    }
  }
}
