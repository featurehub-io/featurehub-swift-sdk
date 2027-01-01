import Foundation
import XCTest
@testable import featurehub_swift_sdk

/// What reaches a real server, through the public API
final class WireTests: XCTestCase {
  // the host's own query, with and without a slash before it
  private let hosts = ["/edge?tenant=omu%20co&z=1&a=2", "/edge/?tenant=omu%20co&z=1&a=2"]
  private let theirs = "tenant=omu%20co&z=1&a=2"

  func testEveryKeyIsPolledForInOrder() async throws {
    let keys = ["default/uni/ling", "default/tofu/orm", "default/chago/fiona"]
    for suffix in ["", "*juad"] {
      let server = try TestServer { _, _, exchange in
        let all = ["ling", "orm", "fiona"].map { environment(feature($0, "\"kwong \($0)\"")) }
        exchange.respond(200, "[\(all.joined(separator: ","))]")
      }
      let config = try EdgeFeatureHubConfig(server.url, keys.map { $0 + suffix }).passivePolling(60)
      let context = try await config.newContext().user("lingling").build()
      let ready = await config.waitForReadiness(timeoutInSeconds: 5)
      XCTAssertEqual(ready, .ready)

      let target = try XCTUnwrap(server.requests.first?.target)
      let sent = target.split(separator: "?")[1].split(separator: "&").filter { $0.hasPrefix("apiKey=") }.map(String.init)
      // a slash is encoded and a star isn't, as encodeURIComponent has it
      XCTAssertEqual(sent, keys.map { "apiKey=" + $0.replacingOccurrences(of: "/", with: "%2F") + suffix })
      XCTAssertEqual(["ling", "orm", "fiona"].map { context.string($0) }, ["kwong ling", "kwong orm", "kwong fiona"])
      config.close()
    }
  }

  func testAHostsQueryIsKeptWhenPolling() async throws {
    for host in hosts {
      let server = try TestServer { _, _, exchange in exchange.respond(200, "[\(environment(feature("orm", "\"sirilak\"")))]") }
      let config = try EdgeFeatureHubConfig(server.url + host + "&sdk_version=9&contextSha=x&apiKey=y", ["default/uni/ling*orm"]).passivePolling(60)
      _ = config.newContext()
      _ = await config.waitForReadiness(timeoutInSeconds: 5)
      XCTAssertEqual(server.requests.first?.target,
        "/edge/features?\(theirs)&apiKey=default%2Funi%2Fling*orm&contextSha=0&sdk_version=2")
      config.close()
    }
  }

  func testAHostsQueryIsKeptWhenStreaming() async throws {
    for host in hosts {
      let server = try TestServer { _, _, exchange in
        exchange.stream()
        exchange.event("features", "[\(feature("orm", "\"sirilak\""))]")
      }
      let config = try EdgeFeatureHubConfig(server.url + host + "&sdk_version=9&contextSha=x", ["default/uni/ling*orm"]).streaming()
      _ = config.newContext()
      _ = await config.waitForReadiness(timeoutInSeconds: 5)
      XCTAssertEqual(server.requests.first?.target, "/edge/features/default/uni/ling*orm?\(theirs)&contextSha=0&sdk_version=2")
      config.close()
    }
  }

  func testAHostsQueryIsKeptWhenUpdating() async throws {
    let server = try TestServer { _, _, exchange in exchange.respond(200) }
    for host in hosts {
      let ours = "&apiKey=x&contextSha=y&sdk_version=9&xfeaturehub=userkey%3Dfiona"
      let updater = FeatureUpdater(server.url + host + ours, "default/uni/ling*orm", headers: ["x-shop": "omu"])
      let result = await updater.setLock("kwong/pastry?#%กรณ์", true)
      XCTAssertEqual(result.outcome, .applied)
    }
    let key = "kwong%2Fpastry%3F%23%25%E0%B8%81%E0%B8%A3%E0%B8%93%E0%B9%8C"
    XCTAssertEqual(server.requests.map { $0.target }, hosts.map { _ in "/edge/features/default/uni/ling*orm/\(key)?\(theirs)" })
    XCTAssertEqual(server.requests.map { $0.headers["x-shop"] }, ["omu", "omu"])
  }

  /// Fixtures/request_urls.json is a copy of the one in featurehub-sdk-docs. A cache keys on the URL, so
  /// every SDK has to send exactly these.
  private struct URLs: Decodable {
    struct Edge: Decodable {
      let name: String, host: String, api_keys: [String], context: [String: [String]], x_featurehub: String?
      let poll: String, stream: String?, feature_key: String?, update: String?
    }
    struct Snapshot: Decodable { let name: String, url: String, context: [String: [String]], request: String }

    let edge: [Edge]
    let snapshot: [Snapshot]
  }

  func testEveryUrlIsTheOneEverySDKSends() async throws {
    let file = try XCTUnwrap(Bundle.module.url(forResource: "request_urls", withExtension: "json", subdirectory: "Fixtures"))
    let urls = try JSONDecoder().decode(URLs.self, from: Data(contentsOf: file))
    XCTAssertFalse(urls.edge.isEmpty || urls.snapshot.isEmpty)

    // asserted together, as XCTest can lose failures which come soon after another
    var wrong: [String] = []
    func check(_ name: String, _ expected: String, _ site: String, header: String? = nil, _ send: (String) async throws -> Void) async throws {
      let server = try answering()
      try await send(server.url)
      let sent = Set(server.requests.map { "\($0.target) \($0.headers["x-featurehub"] ?? "")" })
      let right = "\(expected.dropFirst(site.count)) \(header ?? "")"
      if sent != [right] {
        wrong.append("\(name): \(sent.sorted()) rather than \(right)")
      }
    }
    func use(_ config: EdgeFeatureHubConfig, _ attributes: [String: [String]]) async throws {
      let context = config.newContext()
      attributes.forEach { context.attributes($0.key, $0.value) }
      try await context.build()
      let ready = await config.waitForReadiness(timeoutInSeconds: 5)
      XCTAssertEqual(ready, .ready, config.baseUrl)
      config.close()
    }

    let edge = "https://edge.example.com"
    for entry in urls.edge {
      // our server can't have the names some of them are for
      guard entry.host.hasPrefix(edge) else {
        let requests = EdgeRequests(entry.host)
        let sha = EvaluationAttributes.contextSha(entry.x_featurehub)
        XCTAssertEqual(requests.poll(apiKeys: entry.api_keys, contextSha: sha)?.absoluteString, entry.poll, entry.name)
        XCTAssertEqual(requests.stream(apiKey: entry.api_keys[0], contextSha: sha)?.absoluteString, entry.stream, entry.name)
        XCTAssertEqual(requests.update(apiKey: entry.api_keys[0], featureKey: entry.feature_key ?? "")?.absoluteString, entry.update, entry.name)
        continue
      }
      let host = entry.host.dropFirst(edge.count)
      try await check("poll, \(entry.name)", entry.poll, edge, header: entry.x_featurehub) {
        try await use(try EdgeFeatureHubConfig($0 + host, entry.api_keys).passivePolling(60), entry.context)
      }
      if let stream = entry.stream {
        try await check("stream, \(entry.name)", stream, edge, header: entry.x_featurehub) {
          try await use(try EdgeFeatureHubConfig($0 + host, entry.api_keys).streaming(), entry.context)
        }
      }
      if let update = entry.update, let key = entry.feature_key {
        try await check("update, \(entry.name)", update, edge) {
          _ = await FeatureUpdater($0 + host, entry.api_keys[0]).setLock(key, true)
        }
      }
    }

    let site = "https://my.app"
    for entry in urls.snapshot {
      try await check("snapshot, \(entry.name)", entry.request, site) {
        try await use(try EdgeFeatureHubConfig(featuresUrl: $0 + entry.url.dropFirst(site.count)), entry.context)
      }
    }
    XCTAssert(wrong.isEmpty, "\(wrong.count) wrong:\n\(wrong.joined(separator: "\n"))")
  }

  func testYourOwnServersUrlKeepsItsEscapesWithoutAContext() {
    for (url, sent) in [("http://omu.co/api/?t=%7e&shop=omu co&", "http://omu.co/api/?t=%7e&shop=omu%20co&"), ("http://omu.co/api/?", "http://omu.co/api/?"),
                        ("http://omu.co/api", "http://omu.co/api")] {
      XCTAssertEqual(SnapshotRequestor.url(url, attributes: [:])?.absoluteString, sent)
    }
  }

  private func answering() throws -> TestServer {
    try TestServer { request, _, exchange in
      if request.headers["accept"] == "text/event-stream" {
        exchange.stream()
        exchange.event("features", "[\(feature("orm", "\"sirilak\""))]")
      } else {
        // your own server gives the features, and Edge the environments they are in
        let orm = feature("orm", "\"sirilak\"")
        exchange.respond(200, "[\(request.target.contains("apiKey=") ? environment(orm) : orm)]")
      }
    }
  }

  func testTheEscapesOfAHostsQueryAreNotRewritten() async throws {
    let query = "t=%7e%7E%41%2d%e0+x%20&flag&t=2"
    let server = try answering()
    let host = server.url + "/edge/?" + query
    for config in [try EdgeFeatureHubConfig(host, ["uni/ling*orm"]).passivePolling(60), try EdgeFeatureHubConfig(host, ["uni/ling*orm"]).streaming(),
                   try EdgeFeatureHubConfig(featuresUrl: host, sendContext: false)] {
      _ = config.newContext()
      let ready = await config.waitForReadiness(timeoutInSeconds: 5)
      XCTAssertEqual(ready, .ready)
      config.close()
    }
    _ = await FeatureUpdater(host, "uni/ling*orm").setLock("orm", true)
    XCTAssertEqual(server.requests.map { $0.target }, [
      "/edge/features?\(query)&apiKey=uni%2Fling*orm&contextSha=0&sdk_version=2",
      "/edge/features/uni/ling*orm?\(query)&contextSha=0&sdk_version=2",
      "/edge/?\(query)",
      "/edge/features/uni/ling*orm/orm?\(query)"
    ])
  }

  func testTheFeaturesUrlHasItsPathBeforeTheHostsQuery() throws {
    for host in hosts {
      XCTAssertEqual(try EdgeFeatureHubConfig("https://omu.co" + host, ["uni/ling"]).featuresUrl, "https://omu.co/edge/features?\(theirs)")
    }
    for host in ["https://omu.co/edge", "https://omu.co/edge/", "https://omu.co/edge/features"] {
      XCTAssertEqual(try EdgeFeatureHubConfig(host, ["uni/ling"]).featuresUrl, "https://omu.co/edge/features")
    }
  }

  func testOnlyAMissingDateIsNow() async throws {
    let types = ["DATE", "DATETIME"]
    let server = try TestServer { _, _, exchange in
      let features = types.flatMap { type in
        ["GREATER", "NOT_EQUALS"].map { conditional in
          feature("\(type)-\(conditional)", "\"closed\"", extra: #","strategies":[{"id":"s","value":"open","attributes":[{"conditional":"\#(conditional)","fieldName":"opened","type":"\#(type)","values":["2020-01-01\#(type == "DATE" ? "" : "T00:00:00Z")"]}]}]"#)
        }
      }
      exchange.respond(200, #"[{"id":"e1","features":[\#(features.joined(separator: ","))]}]"#)
    }
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling*orm"]).passivePolling(60)
    let context = config.newContext()
    _ = await config.waitForReadiness(timeoutInSeconds: 5)

    for type in types {
      for conditional in ["GREATER", "NOT_EQUALS"] {
        let key = "\(type)-\(conditional)"
        XCTAssertEqual(context.clear().string(key), "open", "\(key), missing")
        XCTAssertEqual(context.attributes("opened", []).string(key), "closed", "\(key), empty")
        XCTAssertEqual(context.attributes("opened", ["tofu"]).string(key), "closed", "\(key), not a date")
      }
    }
    config.close()
  }

  /// these are the SDK's own, wherever the application puts them
  func testProtocolHeadersInTheSessionConfigurationAreNotSent() async throws {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.httpAdditionalHeaders = ["X-FeatureHub": "plan=old", "if-none-match": "stale", "Last-Event-ID": "9", "x-shop": "omu"]
    for streaming in [false, true] {
      let server = try TestServer { _, _, exchange in
        if streaming {
          exchange.stream()
          exchange.event("features", "[\(feature("orm", "\"x\""))]")
        } else {
          exchange.respond(200, "[\(environment(feature("orm", "\"x\"")))]")
        }
      }
      let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling*orm"]).sessionConfiguration(configuration)
      if streaming { try config.streaming() }
      _ = config.newContext()
      await waitUntil { config.repository.readiness == .ready }
      let headers = try XCTUnwrap(server.requests.first).headers
      XCTAssertEqual(["x-featurehub", "if-none-match", "last-event-id", "x-shop"].map { headers[$0] }, [nil, nil, nil, "omu"], "\(streaming)")
      config.close()
    }
    let server = try TestServer { _, _, exchange in exchange.respond(200) }
    _ = await FeatureUpdater(server.url, "uni/ling", sessionConfiguration: configuration).setLock("orm", true)
    let headers = try XCTUnwrap(server.requests.first).headers
    XCTAssertEqual(["x-featurehub", "if-none-match", "last-event-id", "x-shop"].map { headers[$0] }, [nil, nil, nil, "omu"])
    XCTAssertEqual(configuration.httpAdditionalHeaders?.count, 4) // it is the application's
  }

  /// some libraries decode a path's escapes, or write them in uppercase, and caches would see another address
  func testAPathsEscapesAreSentAsTheyWereGiven() async throws {
    let server = try TestServer { request, _, exchange in
      if request.headers["accept"] == "text/event-stream" {
        exchange.stream()
        exchange.event("features", "[]")
      } else {
        exchange.respond(200, "[]")
      }
    }
    let host = server.url + "/a%7eb%7E%2d"
    for streaming in [false, true] {
      let config = try EdgeFeatureHubConfig(host, ["uni/ling"])
      if streaming { try config.streaming() }
      try await config.newContext().user("ling").build()
      config.close()
    }
    _ = await FeatureUpdater(host, "uni/ling").setLock("orm", true)
    XCTAssertEqual(server.requests.map { $0.target.hasPrefix("/a%7eb%7E%2d/features") }, [true, true, true], "\(server.requests.map { $0.target })")
  }

  /// it is most likely a password, and Apple's systems decode some of them and ask a DNS server for the name
  func testAHostNameWithAnEscapeIsRefused() {
    func urls(_ host: String) -> [URL?] {
      let requests = EdgeRequests(host)
      return [requests.poll(apiKeys: ["uni/ling"], contextSha: "0"), requests.stream(apiKey: "uni/ling", contextSha: "0"),
              requests.update(apiKey: "uni/ling", featureKey: "orm"), SnapshotRequestor.url(host, attributes: [:]),
              SnapshotRequestor.url(host, attributes: ["userkey": ["ling"]])]
    }
    for host in ["http://kwongpastry%40omu.example.com", "https://kwong%25pastry", "http://kwong%C3%A9:8085/uni", "http://kwongpastry%2Funi?shop=omu",
                 "HTTP://ling:fwend@kwong%21pastry/", "http://ling:fwend@orm@kwong%3Apastry", "//kwong%25pastry", "http://[::1]%25pastry",
                 "http://kwong%25x/", "\u{0}http://kwong%25x/", "\u{1}http://kwong%25x/", " http://kwong%25x/", "h\tttp:/\n/kwong%25x/"] {
      XCTAssertEqual(urls(host), [nil, nil, nil, nil, nil], host)
    }
    // Apple's systems connect however many slashes there are, none included, and whichever way some of them lean
    for scheme in ["http:", "HTTPS:", " http:"] {
      for slashes in ["", "/", "\\", "//", "/\\", "\\/", "\\\\", "///", "/\\/", "//\\/"] {
        for name in ["kwong%61x/", "ling@kwong%C3%A9", "ling:fwend@orm@kwong%25pastry:8085/uni"] {
          XCTAssertEqual(urls(scheme + slashes + name), [nil, nil, nil, nil, nil], scheme + slashes + name)
        }
      }
    }
    for host in ["\\\\kwong%61x/", "/\\kwong%61x/", "///kwong%61x/"] {
      XCTAssertEqual(urls(host), [nil, nil, nil, nil, nil], host)
    }
    // anywhere else can have one
    for host in ["http://omu.example.com/kwong%20pastry", "http://li%40ng:kwong%25pastry@omu.example.com:8085", "http://ling:fwend@kwong%25pastry@omu.example.com",
                 "http://omu.example.com?shop=omu%26co",
                 "http://omu.example.com?shop=http://omu%26co", "http://omu.example.com/a//kwong%25pastry", "http:/omu.example.com/kwong%20pastry", "omu.example.com:8085/kwong%20pastry",
                 "omu.example.com/kwong%20pastry", "http://[fe80::1%25en0]:8085/uni"] {
      XCTAssertFalse(urls(host).contains(nil), host)
    }
  }
}
