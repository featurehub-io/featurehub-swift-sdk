import AnyCodable
import Foundation
import XCTest
@testable @_spi(FeatureHub) import featurehub_swift_sdk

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
    try await ctx.attributes("tags", ["a", "b,c"]).user("ling").attribute("plan", "kwong pastry").country(.thailand).build()
    XCTAssertEqual(ctx.string("who"), "0")
    XCTAssertEqual(server.requests[0].target, "/api?app=web&country=thailand&plan=kwong%20pastry&tags=a&tags=b%2Cc&userkey=ling")
    XCTAssertEqual(server.requests[0].headers["x-shop"], "omu")
    XCTAssertNil(server.requests[0].headers["x-featurehub"])

    // the sha is used when there is no etag
    let edge = try XCTUnwrap(config._edge as? UseBasedEdge)
    XCTAssertEqual(edge.etag, "\"abc0\"")

    // there, a failure, and back again. A 304 would leave the repository without the right features
    try await ctx.clear().user("ling").attribute("plan", "tofu").build()
    try await ctx.clear().user("ling").attribute("plan", "char-siu").build()
    XCTAssertEqual(ctx.readiness, .stalled)
    try await ctx.clear().user("ling").attribute("plan", "tofu").build()
    XCTAssertEqual(ctx.readiness, .ready)
    XCTAssertEqual(ctx.string("who"), "3")
    XCTAssertEqual(server.requests.map { $0.headers["if-none-match"] }, [nil, nil, nil, nil])
  }

  func testYourOwnServerCanLeaveEvaluatingToUs() async throws {
    let strategies = #","strategies":[{"id":"nz","value":"green","attributes":[{"conditional":"EQUALS","fieldName":"userkey","type":"STRING","values":["orm"]}]}]"#
    let server = try TestServer { _, _, exchange in exchange.respond(200, "[\(feature("colour", "\"blue\"", extra: strategies))]") }
    let config = try EdgeFeatureHubConfig(featuresUrl: server.url + "/api", sendContext: false)
    let ctx = try await config.newContext().user("orm").build()
    await config.waitForReadiness()
    XCTAssertEqual(ctx.string("colour"), "green")
    XCTAssertEqual(server.requests.map { $0.target }, ["/api"])
  }

  func testYourOwnServersFailures() async throws {
    for (status, body, dead) in [(401, "", true), (408, "", true), (429, "", false), (500, "", false), (236, "[]", false),
                                 (200, #"{"features":[{"id":"a","key":"k","type":"STRING"}]}"#, false), (200, #"{"sha":"x"}"#, false), (200, "<html/>", false)] {
      let server = try TestServer { _, _, exchange in exchange.respond(status, body) }
      let config = try EdgeFeatureHubConfig(featuresUrl: server.url)
      try await config.newContext().build()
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
    let ctx = try await config.newContext().user("ling").build()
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

    let ctx = try await config.newContext().user("ling").build()
    XCTAssertEqual(target.contextHeader, "userkey=ling")
    XCTAssertEqual(ctx.string("orm"), "hub")
    await waitUntil { store.seen.values.last == "featurehub-edge features [\"orm\"]" }
  }

  /// closing can come while the store is attaching, or before
  func testAStoreIsClosedHoweverLateItAttaches() throws {
    final class SlowStore: FeatureStore {
      var onAttach: (() throws -> Void)?
      let calls = Recorder<String>()
      func attach(_ target: FeatureStoreTarget) throws {
        calls.add("attach")
        try onAttach?()
      }
      func close() { calls.add("close") }
    }
    let config = try EdgeFeatureHubConfig("http://localhost", ["uni/ling"])
    let store = SlowStore()
    store.onAttach = { config.close() }
    config.featureStore(store)
    XCTAssertEqual(store.calls.values, ["attach", "close"])
    config.close()
    XCTAssertEqual(store.calls.values, ["attach", "close"])

    let late = SlowStore()
    config.featureStore(late)
    XCTAssertEqual(late.calls.values, [])
  }

  func testWhetherAStoresFeaturesAreEvaluatedHere() throws {
    for sendContext in [true, false] {
      let store = MemoryStore()
      try EdgeFeatureHubConfig(featuresUrl: "http://localhost/api", sendContext: sendContext).featureStore(store)
      XCTAssertEqual(store.target?.clientEvaluated, !sendContext)
    }
    for (key, expected) in [("uni/ling*orm", true), ("uni/ling", false)] {
      let store = MemoryStore()
      try EdgeFeatureHubConfig("http://localhost", [key]).featureStore(store)
      XCTAssertEqual(store.target?.clientEvaluated, expected)
    }
  }

  /// answers over and over for the context it was last told of, however late that makes it
  private final class Answering: EdgeService, @unchecked Sendable {
    let target: FeatureSourceTarget
    private let lock = NSLock()
    private var answer: () -> Void = {}
    private var closed = false

    init(_ target: FeatureSourceTarget) {
      self.target = target
      for _ in 0..<2 {
        Thread.detachNewThread { [self] in
          while !lock.synchronized({ closed }) {
            lock.synchronized { answer }()
            usleep(UInt32.random(in: 1...40))
          }
        }
      }
    }

    func poll() async {}
    func context_change(_ header: String) async {
      let receiver = target.receiver(forContext: header)
      let state = FeatureState(featureId: "1", key: "who", version: 1, type: .string, value: AnyCodable(header))
      lock.synchronized { answer = { receiver.receive(features: [state], source: FeatureSource.featureHub) } }
    }
    func close() { lock.synchronized { closed = true } }
  }

  func testALateAnswerIsNeverTakenForTheNewContexts() async throws {
    let config = try EdgeFeatureHubConfig("http://localhost", ["uni/ling"]).featureSource { Answering($0) }
    let context = try XCTUnwrap(config.newContext() as? ServerEvalFeatureContext)
    var wrong = 0
    for number in 0..<1000 {
      let header = "plan=always-wonder\(number),userkey=ling"
      context.user("ling").attribute("plan", "always-wonder\(number)")
      _ = try context.queueContextChange()
      let end = Date() + 5
      var held = context.held("who", config.repo)
      while held.header != header && Date() < end {
        await Task.yield()
        held = context.held("who", config.repo)
      }
      if held.state?.value != AnyCodable(header) { wrong += 1 }
    }
    config.close()
    XCTAssertEqual(wrong, 0)
  }

  func testAContextsReceiverStopsWithIt() async throws {
    let source = Calls()
    var target: FeatureSourceTarget?
    let config = try EdgeFeatureHubConfig("http://localhost", ["uni/ling"]).featureSource { target = $0; return source }
    let state = FeatureState(featureId: "1", key: "who", version: 1, type: .string, value: "mango")
    let context = try await config.newContext().user("ling").attribute("plan", "always-wonder").build()
    let first = try XCTUnwrap(target).receiver(forContext: "plan=always-wonder,userkey=ling")
    first.receive(features: [state], source: FeatureSource.featureHub)
    XCTAssertEqual(context.string("who"), "mango")

    try await context.user("ling").attribute("plan", "keep-silent").build()
    first.receive(features: [], source: FeatureSource.featureHub)
    first.receive(deleted: state, source: FeatureSource.featureHub)
    first.receive(feature: FeatureState(featureId: "1", key: "who", version: 2, type: .string, value: "late"), source: FeatureSource.featureHub)
    first.receiveFailure()
    first.markEnvironmentStale()
    XCTAssertEqual(context.string("who"), "mango")
    XCTAssertEqual(context.readiness, .stalled)
    XCTAssertFalse(config.connectionFailed)
    XCTAssertFalse(config.environmentStale)

    // the same context again is another one, as what was asked for the first time may be out of date
    try await context.user("ling").attribute("plan", "always-wonder").build()
    first.receive(features: [], source: FeatureSource.featureHub)
    XCTAssertEqual(context.string("who"), "mango")
    XCTAssertEqual(context.readiness, .stalled)
    target?.receiver(forContext: "plan=keep-silent,userkey=ling").receiveFailure()
    XCTAssertFalse(config.connectionFailed)
    target?.receiver(forContext: "plan=always-wonder,userkey=ling").receiveFailure()
    XCTAssertTrue(config.connectionFailed)
    config.close()
  }

  private final class Calls: EdgeService {
    let made = Recorder<String>()
    func poll() async { made.add("poll") }
    func context_change(_ header: String) async { made.add("context") }
    func close() { made.add("close") }
  }

  /// an application may give each of its user's configs the same source, one after another
  func testASourceCanBeUsedAgainAfterItsConfigIsClosed() async throws {
    let source = Calls()
    func start(_ plan: String, version: Int64) async throws -> (EdgeFeatureHubConfig, ClientContext) {
      var target: FeatureSourceTarget?
      let config = try EdgeFeatureHubConfig("http://localhost", ["uni/ling"]).featureSource { target = $0; return source }
      let context = try await config.newContext().user("ling").attribute("plan", plan).build()
      let state = FeatureState(featureId: "1", key: "plan", version: version, type: .string, value: AnyCodable(plan))
      try XCTUnwrap(target).receiver(forContext: "plan=\(plan),userkey=ling").receive(features: [state], source: FeatureSource.featureHub)
      XCTAssertEqual(context.string("plan"), plan)
      XCTAssertEqual(context.readiness, .ready)
      return (config, context)
    }
    let (first, old) = try await start("free", version: 7)
    first.close()
    let before = source.made.values.count

    // the versions of a new plan's features can be lower
    let (second, context) = try await start("paid", version: 1)
    XCTAssertTrue(source.made.values.dropFirst(before).contains("context"))
    XCTAssertEqual(old.string("plan"), "free")
    XCTAssertEqual(context.string("plan"), "paid")
    second.close()
  }

  /// a source that is closed before its turn isn't asked for anything
  func testAClosedSourceIsNotToldOfAContext() async throws {
    var late = 0
    for _ in 0..<300 {
      let source = Calls()
      let config = try EdgeFeatureHubConfig("http://localhost", ["uni/ling"]).featureSource { _ in source }
      let context = config.newContext().user("ling")
      await withTaskGroup(of: Void.self) { group in
        group.addTask { try! await context.build() }
        group.addTask {
          usleep(UInt32.random(in: 0...60))
          config.close()
        }
      }
      await pause(0.001)
      if let closed = source.made.values.firstIndex(of: "close"), closed < source.made.values.count - 1 { late += 1 }
    }
    // closing can come between looking whether it is closed and calling it, but that is rare
    XCTAssertLessThan(late, 3)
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
