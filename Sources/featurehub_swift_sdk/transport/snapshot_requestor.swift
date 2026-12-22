import Foundation

/// Asks your own server for features, which it has evaluated for the context (or is passing on for us to
/// evaluate).
internal final class SnapshotRequestor: ContextFeatureRequestor {
  private let url: String
  private let sendContext: Bool
  private let options: HTTPOptions
  private let client: HTTPClient

  init(_ url: String, sendContext: Bool, options: HTTPOptions) {
    self.url = url
    self.sendContext = sendContext
    self.options = options
    client = HTTPClient(options)
  }

  // {"sha": "..", "features": [..]}, or just the features
  internal struct Snapshot: Decodable {
    let sha: String?
    let features: [FeatureState]

    private enum CodingKeys: CodingKey {
      case sha, features
    }

    init(from decoder: Decoder) throws {
      if let container = try? decoder.container(keyedBy: CodingKeys.self) {
        sha = try? container.decode(String.self, forKey: .sha)
        features = try container.decode([FeatureState].self, forKey: .features)
      } else {
        sha = nil
        features = try [FeatureState](from: decoder)
      }

      if let invalid = features.first(where: { !$0.isValid }) {
        throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: decoder.codingPath,
          debugDescription: "feature \(invalid.key) has no version or type"))
      }
    }
  }

  /// the context goes on the end of the url's own parameters, replacing any with the same name
  internal static func url(_ url: String, attributes: [String: [String]]) -> URL? {
    let attributes = attributes.filter { !$0.value.isEmpty }
    if attributes.isEmpty {
      return URL(string: url)
    }

    let parts = url.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
    let theirs = (parts.count == 1 ? "" : parts[1]).split(separator: "&").filter { parameter in
      let name = parameter.prefix(while: { $0 != "=" }).replacingOccurrences(of: "+", with: " ")
      return attributes[name.removingPercentEncoding ?? name] == nil
    }.map(String.init)

    let userKey = ContextKeys.userKey.rawValue
    let ours = attributes.keys.sorted { $0 == userKey ? $1 != userKey : $1 != userKey && $0 < $1 }.flatMap { name in
      attributes[name]!.map { "\(percentEncode(name))=\(percentEncode($0))" }
    }
    return URL(string: "\(parts[0])?\((theirs + ours).joined(separator: "&"))")
  }

  func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?,
                        attributes: [String: [String]]) async -> Response<[FeatureEnvironmentCollection]>? {
    guard let url = SnapshotRequestor.url(url, attributes: sendContext ? attributes : [:]) else {
      logger.error("the features url isn't a valid URL")
      return nil
    }

    let request = options.request(url, ["Accept": "application/json", "If-None-Match": etag])

    do {
      let reply = try await client.send(request)
      let status = reply.response.statusCode

      if status == 200 {
        let snapshot = try JSONDecoder().decode(Snapshot.self, from: reply.body)
        let etag = reply.response.value(forHTTPHeaderField: "ETag") ?? snapshot.sha.map { "\"\($0)\"" }
        return Response(statusCode: 200, header: etag.map { ["ETag": $0] } ?? [:],
          body: [FeatureEnvironmentCollection(id: UUID(featureHubId: ""), features: snapshot.features)], bodyData: reply.body)
      }

      // unlike FeatureHub, a server may ask us to slow down. The other statuses which FeatureHub gives a
      // meaning don't have one here
      if status == 304 || ((400..<500).contains(status) && status != 429) {
        return Response(response: reply.response, body: [], bodyData: reply.body)
      }
      logger.warning("the features server answered with \(status), it will be asked again later")
    } catch {
      logger.warning("couldn't get features from the features server, it will be asked again later: \(error.localizedDescription)")
    }
    return nil
  }

  func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>? {
    await getFeatureStates(apiKeys: apiKeys, contextSha: contextSha, etag: etag, header: header, attributes: [:])
  }
}
