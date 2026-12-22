import AnyCodable
import Foundation
import XCTest
@testable import featurehub_swift_sdk

/// features from places other than FeatureHub, and what goes the other way
final class SourceTests: XCTestCase {
  func testAnUpdateIsSentAndItsOutcomeReturned() async throws {
    let expected: [(Int, FeatureUpdateResult.Outcome, Bool)] = [(200, .applied, true), (201, .applied, true), (202, .unchanged, true),
      (400, .invalid, false), (403, .forbidden, false), (404, .notFound, false), (412, .notPossible, false),
      (503, .unavailable(retryAfter: 7), false), (500, .failed, false), (418, .failed, false)]
    let server = try TestServer { _, count, exchange in exchange.respond(expected[count].0, "", ["Retry-After": "7"]) }
    let updater = FeatureUpdater(server.url + "/?region=isaan", "default/uni/ling*orm", headers: ["x-shop": "omu", "x-featurehub": "a=b"])

    for (status, outcome, success) in expected {
      let result = await updater.setValue("kwong pastry", ["shop": "omu&co"], lock: false)
      XCTAssertEqual(result, FeatureUpdateResult(outcome: outcome, statusCode: status))
      XCTAssertEqual(result.success, success)
    }
    XCTAssertEqual(server.requests.count, expected.count)
    let request = server.requests[0]
    XCTAssertEqual(request.method, "PUT")
    XCTAssertEqual(request.target, "/features/default/uni/ling*orm/kwong%20pastry?region=isaan")
    XCTAssertEqual(request.headers["content-type"], "application/json")
    XCTAssertEqual(request.headers["x-shop"], "omu")
    XCTAssertNil(request.headers["x-featurehub"])
    XCTAssertEqual(try JSONDecoder().decode([String: AnyCodable].self, from: request.body), ["value": #"{"shop":"omu&co"}"#, "lock": false])
  }

  func testWhatIsInAnUpdate() async throws {
    let server = try TestServer { _, _, exchange in exchange.respond(200) }
    let updater = FeatureUpdater(server.url, "uni/ling")
    _ = await updater.setValue("k", true)
    _ = await updater.setValue("k", 3.5, lock: true)
    _ = await updater.clearValue("k")
    _ = await updater.setLock("k", true)
    XCTAssertEqual(try server.requests.map { try JSONDecoder().decode([String: AnyCodable].self, from: $0.body) },
      [["value": true], ["value": 3.5, "lock": true], ["updateValue": true], ["lock": true]])
  }

  func testAnUpdateWithNoAnswerFails() async {
    let result = await FeatureUpdater("http://127.0.0.1:1", "uni/ling").setLock("orm", true)
    XCTAssertEqual(result, FeatureUpdateResult(outcome: .failed, statusCode: nil))
    let now = Date(timeIntervalSince1970: 1445412470)
    XCTAssertEqual(FeatureUpdater.retryAfter("Wed, 21 Oct 2015 07:28:00 GMT", now: now), 10)
    XCTAssertNil(FeatureUpdater.retryAfter("later"))
  }

  // MARK: your own server

  func testYourOwnServerIsSentTheContext() async throws {
    let server = try TestServer { request, count, exchange in
      if count == 2 { return exchange.respond(request.headers["if-none-match"] == nil ? 500 : 304) }
      exchange.respond(200, #"{"sha":"abc\#(count)","features":[\#(feature("who", "\"\(count)\""))]}"#)
    }
    let config = try EdgeFeatureHubConfig(featuresUrl: server.url + "/api?app=web&country=old").headers(["x-shop": "omu"])
    let ctx = config.newContext()
    await ctx.attributes("tags", ["a", "b,c"]).user("ling orm").country(.thailand).build()
    XCTAssertEqual(ctx.string("who"), "0")
    XCTAssertEqual(server.requests[0].target, "/api?app=web&userkey=ling%20orm&country=thailand&tags=a&tags=b%2Cc")
    XCTAssertEqual(server.requests[0].headers["x-shop"], "omu")
    XCTAssertNil(server.requests[0].headers["x-featurehub"])

    // the sha is used when there is no etag
    let edge = try XCTUnwrap(config._edge as? UseBasedEdge)
    XCTAssertEqual(edge.etag, "\"abc0\"")

    // there, a failure, and back again. A 304 would leave the repository without the right features
    await ctx.clear().user("chago").build()
    await ctx.clear().user("fiona").build()
    XCTAssertEqual(ctx.readiness, .stalled)
    await ctx.clear().user("chago").build()
    XCTAssertEqual(ctx.readiness, .ready)
    XCTAssertEqual(ctx.string("who"), "3")
    XCTAssertEqual(server.requests.map { $0.headers["if-none-match"] }, [nil, nil, nil, nil])
  }

  func testYourOwnServerCanLeaveEvaluatingToUs() async throws {
    let strategies = #","strategies":[{"id":"nz","value":"green","attributes":[{"conditional":"EQUALS","fieldName":"userkey","type":"STRING","values":["orm"]}]}]"#
    let server = try TestServer { _, _, exchange in exchange.respond(200, "[\(feature("colour", "\"blue\"", extra: strategies))]") }
    let config = try EdgeFeatureHubConfig(featuresUrl: server.url + "/api", sendContext: false)
    let ctx = await config.newContext().user("orm").build()
    await config.waitForReadiness()
    XCTAssertEqual(ctx.string("colour"), "green")
    XCTAssertEqual(server.requests.map { $0.target }, ["/api"])
  }

  func testYourOwnServersFailures() async throws {
    for (status, body, dead) in [(401, "", true), (408, "", true), (429, "", false), (500, "", false), (236, "[]", false),
                                 (200, #"{"features":[{"id":"a","key":"k","type":"STRING"}]}"#, false), (200, #"{"sha":"x"}"#, false), (200, "<html/>", false)] {
      let server = try TestServer { _, _, exchange in exchange.respond(status, body) }
      let config = try EdgeFeatureHubConfig(featuresUrl: server.url)
      await config.newContext().build()
      XCTAssertEqual(config.repository.readiness, dead ? .failed : .notReady, "\(status) \(body)")
    }
  }

  func testAFeaturesUrlHasToBeOne() {
    XCTAssertThrowsError(try EdgeFeatureHubConfig(featuresUrl: "not a url"))
  }

  // MARK: other sources

  private final class PushSource: EdgeService {
    let target: FeatureSourceTarget
    let headers = Recorder<String>()
    init(_ target: FeatureSourceTarget) { self.target = target }
    func poll() async {}
    func context_change(_ header: String) async {
      headers.add(header)
      target.receiver.receive(features: [FeatureState(featureId: "1", key: "who", version: 1, type: .string, value: AnyCodable(header))], source: FeatureSource.featureHub)
    }
    func close() {}
  }

  func testFeaturesCanComeFromAnythingElse() async throws {
    var source: PushSource?
    let config = try EdgeFeatureHubConfig("http://localhost", ["uni/ling"]).headers(["a": "b"]).featureSource {
      source = PushSource($0)
      return source!
    }
    let ctx = await config.newContext().user("ling").build()
    XCTAssertEqual(ctx.string("who"), "userkey=ling")
    XCTAssertEqual(source?.target.sendsContext, true)
    XCTAssertEqual(source?.target.headers, ["a": "b"])
    source?.target.receiver.receiveFailure()
    XCTAssertTrue(config.connectionFailed)
    XCTAssertEqual(ctx.string("who"), "userkey=ling")
  }

  private final class MemoryStore: FeatureStore {
    static let source = "memory"
    var target: FeatureStoreTarget?
    let seen = Recorder<String>()
    func attach(_ target: FeatureStoreTarget) throws {
      self.target = target
      target.receiver.receive(features: [FeatureState(featureId: "s", key: "orm", version: 0, type: .string, value: "stored")], source: MemoryStore.source)
      target.repository.addRawFeatureUpdateListener { [seen] update in
        switch update {
        case .features(let features, let source): seen.add("\(source) features \(features.map { $0.key })")
        case .feature(let feature, let source): seen.add("\(source) feature \(feature.key)")
        case .deleted(let feature, let source): seen.add("\(source) deleted \(feature.key)")
        }
      }
    }
    func close() {}
  }

  func testAStoresFeaturesAreThereFirst() async throws {
    let store = MemoryStore()
    let server = try TestServer { _, _, exchange in exchange.respond(200, "[\(environment(feature("orm", "\"hub\"", version: 0)))]") }
    let config = try EdgeFeatureHubConfig(server.url + "/", ["default/uni/ling"]).featureStore(store)
    XCTAssertEqual(config.repository.readiness, .ready)
    XCTAssertEqual(config.repository.feature("orm").string, "stored")
    let target = try XCTUnwrap(store.target)
    XCTAssertEqual(target.environmentId, "uni")
    XCTAssertEqual(target.featureUrl, server.url + "/features/default/uni/ling")
    XCTAssertTrue(target.connectsToFeatureHub && !target.clientEvaluated && target.sendsContext)
    XCTAssertNil(target.contextHeader)

    let ctx = await config.newContext().user("ling").build()
    XCTAssertEqual(target.contextHeader, "userkey=ling")
    XCTAssertEqual(ctx.string("orm"), "hub")
    await waitUntil { store.seen.values.last == "featurehub-edge features [\"orm\"]" }
  }

  func testTheEnvironmentOfAKey() {
    func environment(_ key: String?) -> String {
      FeatureStoreTarget(receiver: Repository(), repository: Repository(), host: nil, apiKey: key, featuresUrl: nil, sendsContext: false, currentHeader: { nil }).environmentId
    }
    XCTAssertEqual(["default/a1b2c3/key*secret", "a1b2c3/key", "nonsense", nil].map(environment),
      ["a1b2c3", "a1b2c3", "3ea0f571-c153-48bf-9543-df76c6f9ca50", "3ea0f571-c153-48bf-9543-df76c6f9ca50"])
  }

  // MARK: usage

  private struct Plugin: UsagePlugin {
    let events = Recorder<UsageEvent>()
    var fails = false
    func send(_ event: UsageEvent) throws {
      if fails { throw RuntimeError("tofu") }
      events.add(event)
    }
  }

  func testUsageGoesToThePlugins() throws {
    let plugin = Plugin()
    let config = try EdgeFeatureHubConfig("http://127.0.0.1:1", ["uni/ling*"]).usagePlugin(Plugin(fails: true)).usagePlugin(plugin)
    config.recordUsage("bought", context: config.newContext().user("ling").attribute("plan", "always wonder"), params: ["value": 99.95])
    config.recordUsage("added", context: config.newContext().session("s1"))
    let events = plugin.events.values
    XCTAssertEqual(events.map { $0.name }, ["bought", "added"])
    XCTAssertEqual(events.map { $0.userKey }, ["ling", "s1"])
    XCTAssertEqual(events.map { $0.contextAttributes }, [["plan": ["always wonder"]], ["session": ["s1"]]])
    XCTAssertEqual(events[0].additionalParams["value"] as? Double, 99.95)
  }
}
