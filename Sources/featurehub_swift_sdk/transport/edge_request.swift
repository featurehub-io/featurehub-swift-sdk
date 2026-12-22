import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// The wire protocol the SDK speaks to FeatureHub Edge. It isn't the SDK's version, and is part of what
/// caches in front of Edge key on, so it only changes when the protocol does.
internal let edgeProtocolVersion = 2

/// The requests made to FeatureHub Edge. Caches key on the whole URL, so the parameters are always in the
/// same order, and there is nothing in them that says which SDK is asking.
internal struct EdgeRequests {
  // the host without a trailing slash or its query string
  private let base: String
  // the host's own query string, which goes before ours
  private let query: String

  private static let ourParameters: Set<String> = ["apiKey", "contextSha", "sdk_version", "xfeaturehub"]

  init(_ host: String) {
    let parts = host.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
    var base = String(parts[0])
    while base.hasSuffix("/") {
      base.removeLast()
    }
    self.base = base

    query = parts.count == 1 ? "" : parts[1].split(separator: "&").filter { parameter in
      let name = parameter.prefix(while: { $0 != "=" })
      return !EdgeRequests.ourParameters.contains(name.removingPercentEncoding ?? String(name))
    }.joined(separator: "&")
  }

  private func url(_ path: String, _ parameters: [(String, String)]) -> URL? {
    let all = (query.isEmpty ? [] : [query]) + parameters.map { "\($0.0)=\(percentEncode($0.1))" }
    return URL(string: "\(base)\(path)" + (all.isEmpty ? "" : "?" + all.joined(separator: "&")))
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
  var headers: [String: String] = [:]
  var sessionConfiguration: URLSessionConfiguration = .default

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
    try await withCheckedThrowingContinuation { continuation in
      session.dataTask(with: request) { data, response, error in
        if let response = response as? HTTPURLResponse, error == nil {
          continuation.resume(returning: HTTPReply(response: response, body: data ?? Data()))
        } else {
          continuation.resume(throwing: error ?? URLError(.badServerResponse))
        }
      }.resume()
    }
  }
}

/// the API key lets anyone read the features, so it isn't logged
internal func withoutKeys(_ text: String, _ apiKeys: [String]) -> String {
  apiKeys.filter { !$0.isEmpty }.reduce(text) {
    $0.replacingOccurrences(of: $1, with: "<API key>").replacingOccurrences(of: percentEncode($1), with: "<API key>")
  }
}
