import AnyCodable
import Foundation
import XCTest
@testable @_spi(FeatureHub) import featurehub_swift_sdk

final class PollingTests: XCTestCase {
  private func edge(_ server: TestServer, _ keys: [String] = ["default/uni/ling"], interval: Int = 60, active: Bool = false,
                    headers: [String: String] = [:]) throws -> (Repository, UseBasedEdge) {
    let repo = Repository()
    let config = try EdgeFeatureHubConfig(server.url, keys)
    let requestor = DefaultFeatureRequestor(server.url, options: HTTPOptions(headers: headers))
    return (repo, UseBasedEdge(repo, config, interval, requestor: requestor, active: active))
  }

  func testAContextIsSentAndGivesTheFeaturesOfEveryEnvironment() async throws {
    let server = try TestServer { _, _, exchange in
      exchange.respond(200, "[\(environment(feature("orm", "\"kornaphat\""))),null,\(environment(feature("chago", "\"fiona\"")))]")
    }
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling", "default/tofu/orm"]).headers(["x-shop": "omu", "X-FeatureHub": "a=b"])
    let changes = Recorder<Set<String>>()
    config.repository.addFeaturesChangedListener(changes.add)

    let ctx = await config.newContext().user("หลิงหลิง").country(.thailand).build()

    XCTAssertEqual(ctx.string("orm"), "kornaphat")
    XCTAssertEqual(ctx.string("chago"), "fiona")
    let request = try XCTUnwrap(server.requests.first)
    let header = "country=thailand,userkey=%E0%B8%AB%E0%B8%A5%E0%B8%B4%E0%B8%87%E0%B8%AB%E0%B8%A5%E0%B8%B4%E0%B8%87"
    XCTAssertEqual(request.headers["x-featurehub"], header)
    XCTAssertEqual(request.headers["x-shop"], "omu")
    XCTAssertEqual(request.target, "/features?apiKey=default%2Funi%2Fling&apiKey=default%2Ftofu%2Form&contextSha=\(sha256(header))&sdk_version=2")
    // they are one set of features, so arrive as one
    await waitUntil { changes.values == [["orm", "chago"]] }
  }

  func testTheEndOfTheOldContextIsNotThatOfTheNew() async throws {
    for (status, secondStatus) in [(403, 200), (236, 200), (403, 403)] {
      let late = OneShot()
      let server = try TestServer { request, _, exchange in
        let old = request.headers["x-featurehub"] == "plan=always-wonder,userkey=ling"
        Task {
          if old { await late.wait() }
          exchange.respond(old ? status : secondStatus, "[\(environment(feature("who", old ? "\"old\"" : "\"new\"")))]")
        }
      }
      let (repo, edge) = try edge(server)
      edge.contextChangeQueued()
      let first = Task { await edge.context_change("plan=always-wonder,userkey=ling") }
      await waitUntil { server.requests.count == 1 }
      edge.contextChangeQueued()
      late.fire()
      await first.value
      await pause(0.2)
      await edge.context_change("plan=keep-silent,userkey=ling")
      XCTAssertEqual(server.requests.count, 2, "\(status)")
      XCTAssertEqual(repo.feature("who").string, secondStatus == 200 ? "new" : nil, "\(status)")
      XCTAssertEqual(repo.connectionFailed, secondStatus == 403, "\(status)")
      XCTAssertFalse(repo.environmentStale, "\(status)")
    }
  }

  /// or a CDN would keep one context's features under another's address
  func testEveryRequestsShaIsOfItsOwnContext() async throws {
    for (mode, start) in modes {
      let server = try TestServer { request, _, exchange in
        let state = feature("who", "\"\(request.headers["x-featurehub"] ?? "")\"")
        if mode == "streaming" {
          exchange.stream()
          exchange.event("features", "[\(state)]", id: "1")
        } else {
          exchange.respond(200, "[\(environment(state))]", ["ETag": "\"1\""])
        }
      }
      let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
      try start(config)
      let context = config.newContext()
      for gap in 0...30 {
        let first = Task { [user = context.user("ling").attribute("plan", "always-wonder\(gap)")] in await user.build() }
        if gap > 0 { await pause(Double(gap) / 1000) }
        _ = await first.value.user("ling").attribute("plan", "keep-silent\(gap)").build()
        let quick = Task { [user = context.user("ling").attribute("plan", "juad\(gap)")] in await user.build() }
        await pause(Double(gap) / 1000)
        await context.user("ling").attribute("plan", "char-siu\(gap)").build()
        _ = await quick.value
        XCTAssertEqual(context.string("who"), "plan=char-siu\(gap),userkey=ling", mode)
      }
      XCTAssertGreaterThan(server.requests.count, 60, mode)
      for request in server.requests {
        let header = try XCTUnwrap(request.headers["x-featurehub"])
        XCTAssert(request.target.contains("contextSha=\(sha256(header))&"), "\(mode) \(header) \(request.target)")
        XCTAssertNil(request.headers["if-none-match"], mode)
        XCTAssertNil(request.headers["last-event-id"], mode)
      }
      config.close()
    }
  }

  func testAnUnchangedAnswerKeepsTheEtag() async throws {
    let server = try TestServer { _, count, exchange in
      switch count {
      case 0: exchange.respond(200, "[\(environment(feature("orm", "1", type: "NUMBER")))]", ["ETag": "\"one\""])
      case 2: exchange.respond(503)
      default: exchange.respond(304, "", ["ETag": "\"other\""])
      }
    }
    let (repo, edge) = try edge(server)
    for _ in 0..<4 {
      edge.ensureCacheExpired()
      await edge.poll()
    }
    XCTAssertEqual(server.requests.map { $0.headers["if-none-match"] }, [nil, "\"one\"", "\"one\"", "\"one\""])
    XCTAssertEqual(repo.feature("orm").number, 1)
    XCTAssertEqual(repo.readiness, .ready)

    await edge.context_change("plan=always-wonder,userkey=ling")
    XCTAssertNil(server.requests.last?.headers["if-none-match"])
  }

  func testReadingAFeatureAsksAgainAfterTheFirstRequestFailed() async throws {
    let server = try TestServer { _, count, exchange in
      exchange.respond(count == 0 ? 503 : 200, "[\(environment(feature("orm", "\"sirilak\"")))]")
    }
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling*orm"]).passivePolling(60)
    let context = config.newContext()
    _ = await config.waitForReadiness(timeoutInSeconds: 1)
    await waitUntil { server.requests.count == 1 }
    await pause(0.1)

    XCTAssertNil(context.string("orm"))
    await pause(0.1)
    XCTAssertEqual(server.requests.count, 1) // no more often than the interval

    try XCTUnwrap(config.getEdge() as? UseBasedEdge).ensureCacheExpired()
    XCTAssertNil(context.string("orm"))
    await waitUntil { context.string("orm") == "sirilak" }
    XCTAssertEqual(server.requests.count, 2)
  }

  func testReadingAFeatureAsksAgainAfterAContextChangeFailed() async throws {
    let server = try TestServer { _, count, exchange in
      exchange.respond(count == 1 ? 503 : 200, "[\(environment(feature("orm", "\"sirilak\"")))]")
    }
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"]).passivePolling(60)
    let context = await config.newContext().user("ling").attribute("plan", "always-wonder").build()
    await context.user("ling").attribute("plan", "keep-silent").build()
    XCTAssertEqual(config.repository.readiness, .stalled)
    XCTAssertNil(context.string("tofu"))
    await pause(0.1)
    XCTAssertEqual(server.requests.count, 2) // no more often than the interval

    try XCTUnwrap(config.getEdge() as? UseBasedEdge).ensureCacheExpired()
    XCTAssertNil(context.string("tofu")) // which isn't held
    await waitUntil { config.repository.readiness == .ready }
    XCTAssertEqual(server.requests.map { $0.headers["x-featurehub"] }, ["plan=always-wonder,userkey=ling", "plan=keep-silent,userkey=ling", "plan=keep-silent,userkey=ling"])
  }

  private typealias Start = (EdgeFeatureHubConfig) throws -> Void
  private let modes: [(String, Start)] = [("passive", { try $0.passivePolling(5) }), ("active", { try $0.activePolling(5) }), ("streaming", { try $0.streaming() })]

  private func answer(_ exchange: TestServer.Exchange, streaming: Bool) {
    if streaming {
      exchange.stream()
      exchange.event("features", "[\(feature("orm", "\"sirilak\""))]")
    } else {
      exchange.respond(200, "[\(environment(feature("orm", "\"sirilak\"")))]")
    }
  }

  func testStartingFromManyThreadsMakesOneConnection() async throws {
    for (mode, start) in modes {
      for key in ["default/uni/ling", "default/uni/ling*orm"] {
        let server = try TestServer { _, _, exchange in self.answer(exchange, streaming: mode == "streaming") }
        let config = try EdgeFeatureHubConfig(server.url, [key])
        try start(config)
        DispatchQueue.concurrentPerform(iterations: 20) { _ in _ = config.start() }
        await waitUntil { config.repository.readiness == .ready }
        await pause(0.1)
        XCTAssertEqual(server.requests.count, 1, "\(mode) \(key)")
        config.close()
      }
    }
  }

  func testStartingOnceAContextHasItsFeaturesDoesNotAskAgain() async throws {
    for (mode, start) in modes {
      let server = try TestServer { _, _, exchange in self.answer(exchange, streaming: mode == "streaming") }
      let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
      try start(config)
      let context = await config.newContext().user("ling").build()
      XCTAssertEqual(config.repository.readiness, .ready, mode)

      let edge = config.getEdge()
      await withTaskGroup(of: Void.self) { group in
        for _ in 0..<20 {
          group.addTask { await edge.poll() }
          group.addTask { await context.build() }
        }
      }
      await pause(0.1)
      XCTAssertEqual(server.requests.count, 1, mode)
      config.close()
    }
  }

  /// the first poll must not take the new context's header, as the context's own request is on its way
  func testConnectingWhileTheContextChangesAsksOnceForEachContext() async throws {
    for (mode, start) in modes where mode != "streaming" {
      let server = try TestServer { _, _, exchange in self.answer(exchange, streaming: false) }
      var expected: [String?] = []
      func connect(_ order: (ServerEvalFeatureContext, EdgeService) async throws -> Void) async throws {
        let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
        try start(config)
        let context = try XCTUnwrap(config.newContext() as? ServerEvalFeatureContext)
        context.user("ling")
        try await order(context, config.getEdge())
        await pause(0.1)
        config.close()
      }

      // the poll is first, and has no context
      try await connect { context, edge in
        await edge.poll()
        await context.build()
      }
      expected += [nil, "userkey=ling"]
      XCTAssertEqual(server.requests.map { $0.headers["x-featurehub"] }, expected, mode)

      // the change is on its way to the edge when it polls
      try await connect { context, edge in
        let polling = try XCTUnwrap(edge as? UseBasedEdge)
        polling.contextChangeQueued()
        await polling.poll()
        await polling.context_change("userkey=ling")
      }
      expected += ["userkey=ling"]
      XCTAssertEqual(server.requests.map { $0.headers["x-featurehub"] }, expected, mode)

      // the change is first
      try await connect { context, edge in
        await context.build()
        await edge.poll()
      }
      expected += ["userkey=ling"]
      XCTAssertEqual(server.requests.map { $0.headers["x-featurehub"] }, expected, mode)

      // and at whatever moment it is
      let before = server.requests.count
      for _ in 0..<200 {
        try await connectAtOnce(server, start)
      }
      await pause(0.1)
      XCTAssertEqual(server.requests.dropFirst(before).filter { $0.headers["x-featurehub"] != nil }.count, 200, mode)
      XCTAssertLessThanOrEqual(server.requests.count - before, 400, mode)
    }
  }

  // each starts at a slightly different time, so that either can be first
  private func connectAtOnce(_ server: TestServer, _ start: (EdgeFeatureHubConfig) throws -> Void) async throws {
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
    try start(config)
    let context = config.newContext()
    let edge = config.getEdge()
    await withTaskGroup(of: Void.self) { group in
      group.addTask {
        usleep(UInt32.random(in: 0...60))
        await context.user("ling").build()
      }
      for _ in 0..<4 {
        group.addTask {
          usleep(UInt32.random(in: 0...200))
          await edge.poll()
        }
      }
    }
    config.close()
  }

  /// answers after a while, though a stream is open from the start
  private func slowly(_ exchange: TestServer.Exchange, _ request: TestServer.Request, streaming: Bool, after delay: TimeInterval) {
    let state = feature("who", "\"\(request.headers["x-featurehub"] ?? "")\"")
    if streaming {
      exchange.stream()
      exchange.event("ack", #"{"status":"discover"}"#)
    }
    DispatchQueue.global().asyncAfter(deadline: .now() + delay) {
      if streaming {
        exchange.event("features", "[\(state)]")
      } else {
        exchange.respond(200, "[\(environment(state))]")
      }
    }
  }

  func testBuildingWaitsForTheFeatures() async throws {
    var early: [String] = []
    for (mode, start) in modes {
      let server = try TestServer { request, _, exchange in self.slowly(exchange, request, streaming: mode == "streaming", after: 0.4) }
      let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
      try start(config)
      let context = await config.newContext().user("ling").build()
      if context.string("who") != "userkey=ling" { early.append("\(mode) first") }

      // two changes, and neither is done until the features for how the context is now are here
      _ = context.country(.thailand)
      let overtaken = Task { () -> String? in
        await context.build()
        return context.string("who")
      }
      await waitUntil { server.requests.count == 2 }
      XCTAssertEqual(context.readiness, .stalled, mode)
      XCTAssertEqual(context.string("who"), "userkey=ling", mode)
      await context.device(.mobile).build()
      let wanted = "country=thailand,device=mobile,userkey=ling"
      if context.string("who") != wanted { early.append("\(mode) second") }
      if await overtaken.value != wanted { early.append("\(mode) overtaken") }
      XCTAssertEqual(context.readiness, .ready, mode)
      config.close()
    }
    XCTAssertEqual(early, [])
  }

  /// a source of the application's which never says that it has finished
  private final class Endless: EdgeService {
    func poll() async {}
    func context_change(_ header: String) async { try? await Task.sleep(nanoseconds: 4_000_000_000) }
    func close() {}
  }

  func testBuildingHasALimitHoweverTheFeaturesCome() async throws {
    var wrong: [String] = []
    for (mode, start) in modes + [("source", { $0.featureSource { _ in Endless() } })] {
      // long after the limit, though they are still used
      let server = try TestServer { request, _, exchange in self.slowly(exchange, request, streaming: mode == "streaming", after: 1.5) }
      let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
      try start(config)
      let context = try XCTUnwrap(config.newContext() as? ServerEvalFeatureContext)
      context.buildLimit = 0.5
      let began = Date()
      await context.user("ling").build()
      let took = Date().timeIntervalSince(began)
      if took < 0.4 || took > 1.2 { wrong.append("\(mode) \(took)") }
      if mode != "source" { await waitUntil { context.string("who") == "userkey=ling" } }

      // and closing ends it before that
      context.buildLimit = 30
      let building = Task { await context.country(.thailand).build() }
      await pause(0.2)
      let closed = Date()
      config.close()
      _ = await building.value
      if Date().timeIntervalSince(closed) > 1 { wrong.append("\(mode) closed") }
    }
    XCTAssertEqual(wrong, [])
  }

  func testAnActivePollThatFailsEndsTheWaitAndIsTriedAgain() async throws {
    let server = try TestServer { request, count, exchange in
      if count < 2 { exchange.respond(503) } else { self.slowly(exchange, request, streaming: false, after: 0) }
    }
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
    config.useRest(1, requestor: DefaultFeatureRequestor(server.url), active: true)
    let context = config.newContext().user("ling")
    let began = Date()
    await context.build()
    XCTAssertLessThan(Date().timeIntervalSince(began), 0.8)
    XCTAssertNil(context.string("who"))
    await waitUntil { context.string("who") == "userkey=ling" }
    XCTAssertEqual(context.readiness, .ready)
    config.close()
  }

  func testClosingEndsTheWaitForFeatures() async throws {
    var slow: [String] = []
    for (mode, start) in modes {
      let server = try TestServer { request, _, exchange in self.slowly(exchange, request, streaming: mode == "streaming", after: 3) }
      let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
      try start(config)
      let context = config.newContext().user("ling")
      let building = Task { await context.build() }
      await waitUntil { server.requests.count == 1 }
      let began = Date()
      config.close()
      _ = await building.value
      if Date().timeIntervalSince(began) > 1 { slow.append(mode) }
    }
    XCTAssertEqual(slow, [])
  }

  func testAContextChangeDoesNotWaitForTheOneBeforeIt() async throws {
    var slow: [String] = []
    for (mode, start) in modes {
      let server = try TestServer { request, _, exchange in
        let user = request.headers["x-featurehub"] ?? ""
        // the first is answered long after we have moved on
        DispatchQueue.global().asyncAfter(deadline: .now() + (user == "plan=always-wonder,userkey=ling" ? 2 : 0)) {
          let state = feature("who", "\"\(user)\"")
          if mode == "streaming" {
            exchange.stream()
            exchange.event("features", "[\(state)]")
          } else {
            exchange.respond(200, "[\(environment(state))]")
          }
        }
      }
      let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
      try start(config)
      let context = config.newContext().user("ling").attribute("plan", "always-wonder")
      let first = Task { await context.build() }
      await waitUntil { server.requests.count == 1 }

      let began = Date()
      await context.user("ling").attribute("plan", "keep-silent").build()
      let took = Date().timeIntervalSince(began)
      if took > 1 || context.string("who") != "plan=keep-silent,userkey=ling" { slow.append("\(mode) \(took) \(context.string("who") ?? "nil")") }
      _ = await first.value
      await pause(2.2) // the first's answer is not for us any more
      if context.string("who") != "plan=keep-silent,userkey=ling" || server.requests.count != 2 { slow.append("\(mode) later \(server.requests.count)") }
      config.close()
    }
    XCTAssertEqual(slow, [])
  }

  func testSeveralContextChangesInQuickSuccessionShareARequest() async throws {
    for (mode, start) in modes {
      let server = try TestServer { _, _, exchange in self.answer(exchange, streaming: mode == "streaming") }
      let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
      try start(config)
      let edge = config.getEdge()
      let changes = try XCTUnwrap(edge as? ContextChangeAware)
      changes.contextChangeQueued()
      await edge.context_change("plan=juad,userkey=ling")
      // all of them are on their way before the edge is given the first
      let plans = ["always-wonder", "keep-silent", "char-siu", "tofu", "uni"]
      for _ in plans { changes.contextChangeQueued() }
      for plan in plans { await edge.context_change("plan=\(plan),userkey=ling") }
      await pause(0.1)
      XCTAssertEqual(server.requests.map { $0.headers["x-featurehub"] }, ["plan=juad,userkey=ling", "plan=uni,userkey=ling"], mode)
      XCTAssertEqual(config.repository.readiness, .ready, mode)
      config.close()
    }
  }

  func testCallersForOneContextShareItsFailure() async throws {
    for (mode, start) in modes {
      let server = try TestServer { _, _, exchange in
        // long enough for all of them to have asked
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) { exchange.respond(503) }
      }
      let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
      try start(config)
      let context = config.newContext().user("ling")
      let began = Date()
      let waited = await withTaskGroup(of: TimeInterval.self) { group -> [TimeInterval] in
        for _ in 0..<20 {
          group.addTask {
            await context.build()
            return Date().timeIntervalSince(began)
          }
        }
        return await group.reduce(into: []) { $0.append($1) }
      }
      // none came back before the failure, or waited for anything after it
      XCTAssertGreaterThan(waited.min()!, 0.4, mode)
      XCTAssertLessThan(waited.max()!, 3, mode)
      await pause(0.1)
      XCTAssertEqual(server.requests.count, 1, mode)
      config.close()
    }
  }

  func testNothingConnectsOnceClosed() async throws {
    var connected: [String] = []
    for (mode, start) in modes {
      for key in ["default/uni/ling", "default/uni/ling*orm"] {
        for started in [true, false] {
          let server = try TestServer { _, _, exchange in self.answer(exchange, streaming: mode == "streaming") }
          let config = try EdgeFeatureHubConfig(server.url, [key])
          try start(config)
          if started {
            await config.newContext().user("ling").attribute("plan", "always-wonder").build()
            await waitUntil { config.repository.readiness == .ready }
          }
          config.close()
          (config.getEdge() as? UseBasedEdge)?.ensureCacheExpired()

          let context = await config.newContext().user("ling").attribute("plan", "keep-silent").build()
          _ = context.string("orm")
          _ = context.string("tofu")
          await pause(0.1)
          if server.requests.count != (started ? 1 : 0) {
            connected.append("\(mode) \(key) \(started ? "started" : "not started")")
          }
        }
      }
    }
    XCTAssertEqual(connected, [])
  }

  func testAFeatureSourceIsNotUsedOnceClosed() async throws {
    final class Source: EdgeService {
      let calls = Recorder<String>()
      func poll() async { calls.add("poll") }
      func context_change(_ header: String) async { calls.add(header) }
      func close() { calls.add("close") }
    }
    for key in ["default/uni/ling", "default/uni/ling*orm"] {
      let source = Source()
      let config = try EdgeFeatureHubConfig("http://localhost", [key]).featureSource { _ in source }
      await config.newContext().user("ling").attribute("plan", "always-wonder").build()
      await waitUntil { source.calls.values.count == 1 }
      config.close()
      config.close()
      let context = await config.newContext().user("ling").attribute("plan", "keep-silent").build()
      _ = context.string("orm")
      await pause(0.05)
      XCTAssertEqual(source.calls.values.dropFirst(), ["close"])
    }
  }

  func testAny4xxIsPermanentAnd5xxIsNot() async throws {
    for (status, requests, readiness) in [(400, 1, Readiness.failed), (401, 1, .failed), (404, 1, .failed), (429, 1, .failed),
                                          (500, 2, .notReady), (503, 2, .notReady)] {
      let server = try TestServer { _, _, exchange in exchange.respond(status, "[]") }
      let (repo, edge) = try edge(server)
      await edge.poll()
      edge.ensureCacheExpired()
      await edge.poll()
      XCTAssertEqual(server.requests.count, requests, "\(status)")
      XCTAssertEqual(repo.readiness, readiness, "\(status)")
      XCTAssertEqual(repo.connectionFailed, readiness == .failed, "\(status)")
    }
  }

  func testABodyThatIsNotFeatureHubsChangesNothing() async throws {
    for body in [#"{"id":"e1","features":[]}"#, #"["e1"]"#, #"[{"id":"e1","features":{"key":"f1"}}]"#, "<html/>", "", #"[{"error":"tofu"}]"#] {
      let server = try TestServer { _, count, exchange in
        exchange.respond(200, count == 0 ? "[\(environment(feature("orm", "\"x\"")))]" : body, ["ETag": "\(count)"])
      }
      let (repo, edge) = try edge(server)
      await edge.poll()
      edge.ensureCacheExpired()
      await edge.poll()
      XCTAssertEqual(server.requests.count, 2)
      XCTAssertEqual(repo.feature("orm").string, "x", body)
      XCTAssertEqual(edge.etag, "0", body)
    }
  }

  func testAFeatureThatCantBeUsedIsLeftOut() async throws {
    let server = try TestServer { _, _, exchange in
      exchange.respond(200, "[" + environment(feature("orm", "\"x\"", extra: #","new-thing":[1]"#), "null", #"{"id":"a","key":"no-version","type":"STRING"}"#,
        #"{"id":"b","key":"no-type","version":1}"#, #"{"id":"c","key":"odd-type","version":1,"type":"PASTRY"}"#,
        #"{"id":"d","key":"fraction","version":2.9,"type":"BOOLEAN","value":true}"#) + "]")
    }
    let (repo, edge) = try edge(server)
    await edge.poll()
    XCTAssertEqual(Set(repo.featureStates.map { $0.key }), ["orm", "fraction"])
    XCTAssertEqual(repo.feature("fraction").version, 2)
  }

  func testAStaleEnvironmentHasItsLastFeaturesAndIsNotAskedAgain() async throws {
    let server = try TestServer { _, _, exchange in exchange.respond(236, "[\(environment(feature("orm", "\"x\"")))]") }
    let (repo, edge) = try edge(server)
    let seen = Recorder<String>()
    repo.addReadinessListener { seen.add("\($0)") }
    repo.addConnectionEventListener { seen.add("\($0)") }
    await edge.poll()
    edge.ensureCacheExpired()
    await edge.poll()
    await edge.context_change("plan=keep-silent,userkey=ling")

    XCTAssertEqual(server.requests.count, 1)
    XCTAssertEqual(repo.feature("orm").string, "x")
    XCTAssertTrue(repo.environmentStale)
    XCTAssertFalse(repo.connectionFailed)
    await waitUntil { seen.values == ["notReady", "ready", "stalled", "environmentStale"] }
  }

  func testTheServersIntervalReplacesOurs() async throws {
    let examples: [([String?], Int, Double)] = [(["30"], 60, 30), (["120"], 60, 120), (["45", "20", "null"], 60, 20), (["3", "40"], 60, 40),
      (["5"], 60, 5), (["4", "5"], 60, 5), (["7.5"], 60, 60), (["\"9\""], 60, 60), ([nil], 60, 60), (["30"], 0, 0)]
    for (asked, configured, expected) in examples {
      let server = try TestServer { _, count, exchange in
        switch count {
        case 0: exchange.respond(200, "[" + asked.map { environment(pollInterval: $0) }.joined(separator: ",") + "]", ["Cache-Control": "max-age=99"])
        case 1: exchange.respond(503)
        default: exchange.respond(200, "[\(environment())]")
        }
      }
      let (_, edge) = try edge(server, interval: configured)
      await edge.poll()
      XCTAssertEqual(edge.timeoutInSeconds, expected, "\(asked)")
      if configured != 0 {
        edge.ensureCacheExpired()
        await edge.poll()
        XCTAssertEqual(edge.timeoutInSeconds, expected, "\(asked)")
        edge.ensureCacheExpired()
        await edge.poll()
        XCTAssertEqual(edge.timeoutInSeconds, Double(configured), "\(asked)")
      }
    }
  }

  func testActivePollingWaitsFromTheEndOfEachPoll() async throws {
    let server = try TestServer { _, count, exchange in
      DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) { exchange.respond(count == 1 ? 500 : 200, "[]") }
    }
    let (_, edge) = try edge(server, interval: 1, active: true)
    await edge.poll()
    await waitUntil(6) { server.requests.count == 3 }
    edge.close()
    let times = server.requests.map { $0.at.timeIntervalSince(server.requests[0].at) }
    XCTAssertEqual(times[1], 1.5, accuracy: 0.35)
    XCTAssertEqual(times[2], 3, accuracy: 0.5)

    await pause(1.8)
    XCTAssertEqual(server.requests.count, 3)
    // a new context still gets its features, but that is all
    await edge.context_change("plan=keep-silent,userkey=ling")
    await pause(1.8)
    XCTAssertEqual(server.requests.count, 4)
  }

  func testAnIntervalOfZeroPollsOnce() async throws {
    for active in [true, false] {
      let server = try TestServer { _, _, exchange in exchange.respond(200, "[\(environment(pollInterval: "5"))]") }
      let (repo, edge) = try edge(server, interval: 0, active: active)
      for _ in 0..<3 {
        await edge.poll()
      }
      await pause(0.2)
      XCTAssertEqual(server.requests.count, 1)
      XCTAssertEqual(repo.readiness, .ready)
    }
  }

  func testIntervalsAreValidated() throws {
    let config = try EdgeFeatureHubConfig("http://localhost", ["omu/co"])
    for interval in [-1, 1, 4] {
      XCTAssertThrowsError(try config.activePolling(interval))
      XCTAssertThrowsError(try config.passivePolling(interval))
    }
    for interval in [0, 5, 60] {
      XCTAssertNoThrow(try config.activePolling(interval))
      XCTAssertNoThrow(try config.passivePolling(interval))
    }
    XCTAssertThrowsError(try EdgeFeatureHubConfig("http://localhost", ["omu/co", "omu/co*"]))
  }

  func testAClientEvaluatedKeyEvaluatesForEachContextHere() async throws {
    let strategies = #","strategies":[{"id":"nz","value":"pavlova","percentage":null,"percentageAttributes":null,"attributes":[{"conditional":"EQUALS","fieldName":"country","type":"STRING","values":["new_zealand"]}]}]"#
    let server = try TestServer { _, _, exchange in exchange.respond(200, "[\(environment(feature("pastry", "\"durian\"", extra: strategies)))]") }
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling*orm"])
    let kiwi = await config.newContext().user("fiona").country(.newZealand).build()
    let thai = await config.newContext().user("ling").country(.thailand).build()
    let readiness = await config.waitForReadiness()

    XCTAssertEqual(readiness, .ready)
    XCTAssertEqual(kiwi.string("pastry"), "pavlova")
    XCTAssertEqual(thai.string("pastry"), "durian")
    XCTAssertEqual(config.repository.feature("pastry").string, "durian")
    XCTAssertEqual(server.requests.count, 1)
    XCTAssertEqual(server.requests[0].target, "/features?apiKey=default%2Funi%2Fling*orm&contextSha=0&sdk_version=2")
    XCTAssertNil(server.requests[0].headers["x-featurehub"])
  }

  func testAFailureAnsweringAContextChangeKeepsTheOldFeatures() async throws {
    let server = try TestServer { _, count, exchange in
      exchange.respond(count == 0 ? 200 : 403, "[\(environment(feature("orm", "\"x\"")))]")
    }
    let config = try EdgeFeatureHubConfig(server.url, ["uni/ling"])
    let seen = Recorder<Readiness>()
    config.repository.addReadinessListener(seen.add)
    let ctx = await config.newContext().user("ling").attribute("plan", "always-wonder").build()
    await ctx.user("ling").attribute("plan", "keep-silent").build()

    XCTAssertEqual(ctx.string("orm"), "x")
    XCTAssertTrue(config.connectionFailed)
    await waitUntil { seen.values == [.notReady, .ready, .stalled] }
  }

  func testAskingForTheSameContextAgainWaitsForItsFeatures() async throws {
    let server = try TestServer { request, count, exchange in
      let user = request.headers["x-featurehub"] ?? ""
      DispatchQueue.global().asyncAfter(deadline: .now() + (count == 0 ? 0 : 0.4)) {
        exchange.respond(200, "[\(environment(feature("orm", "\"\(user)\"")))]")
      }
    }
    let config = try EdgeFeatureHubConfig(server.url, ["uni/ling"]).passivePolling(0)
    let ctx = await config.newContext().user("ling").attribute("plan", "always-wonder").build()
    ctx.user("ling").attribute("plan", "keep-silent")
    let first = Task { await ctx.build() }
    await waitUntil { server.requests.count == 2 }
    await ctx.build()
    XCTAssertEqual(ctx.string("orm"), "plan=keep-silent,userkey=ling")
    _ = await first.value
    await ctx.build()
    XCTAssertEqual(server.requests.count, 2)
  }

  func testAskingForAContextAgainAfterItFailedMakesANewRequest() async throws {
    let server = try TestServer { _, count, exchange in
      exchange.respond(count == 1 ? 500 : 200, "[\(environment(feature("orm", "\"\(count)\"")))]")
    }
    let config = try EdgeFeatureHubConfig(server.url, ["uni/ling"]).passivePolling(0)
    let ctx = await config.newContext().user("ling").attribute("plan", "always-wonder").build()
    await ctx.user("ling").attribute("plan", "keep-silent").build()
    XCTAssertEqual(ctx.string("orm"), "0")
    XCTAssertEqual(ctx.readiness, .stalled)
    await pause(0.2)
    XCTAssertEqual(server.requests.count, 2)

    await ctx.build()
    XCTAssertEqual(ctx.string("orm"), "2")
    XCTAssertEqual(ctx.readiness, .ready)
    XCTAssertEqual(server.requests.count, 3)
  }

  // MARK: when there is nobody to ask again

  func testAConfigThatIsDroppedStopsPolling() async throws {
    let server = try TestServer { _, _, exchange in self.answer(exchange, streaming: false) }
    weak var edge: UseBasedEdge?
    weak var dropped: EdgeFeatureHubConfig?
    try await {
      let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"]).activePolling(5)
      await config.newContext().user("ling").build()
      (edge, dropped) = (config.getEdge() as? UseBasedEdge, config)
      XCTAssertNotNil(edge)
    }()
    await waitUntil { edge == nil && dropped == nil }
  }

  func testAStaleAnswerThatCantBeReadIsAskedForAgain() async throws {
    let server = try TestServer { _, count, exchange in
      exchange.respond(236, count == 0 ? "<html/>" : "[\(environment(feature("orm", "\"sirilak\"")))]")
    }
    let (repo, edge) = try edge(server)
    await edge.poll()
    XCTAssertFalse(repo.environmentStale)
    XCTAssertEqual(repo.readiness, .notReady)
    edge.ensureCacheExpired()
    await edge.poll()
    XCTAssertTrue(repo.environmentStale)
    XCTAssertEqual(repo.feature("orm").string, "sirilak")
    edge.ensureCacheExpired()
    await edge.poll()
    XCTAssertEqual(server.requests.count, 2)
  }

  func testAFailureWaitsForTheIntervalFeatureHubAskedFor() async throws {
    let server = try TestServer { _, count, exchange in
      count == 0 ? exchange.respond(200, "[\(environment(feature("orm", "\"sirilak\""), pollInterval: "600"))]") : exchange.respond(503)
    }
    let (_, edge) = try edge(server, interval: 5)
    await edge.poll()
    edge.ensureCacheExpired()
    await edge.poll()
    XCTAssertEqual(server.requests.count, 2)
    XCTAssertEqual(try XCTUnwrap(edge.timeUntilAskingAgain), 600, accuracy: 5)
  }

  func testWaitingForReadinessAsksAgain() async throws {
    let server = try TestServer { _, count, exchange in count == 0 ? exchange.respond(503) : self.answer(exchange, streaming: false) }
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
    config.useRest(1, requestor: DefaultFeatureRequestor(server.url))
    await config.newContext().user("ling").build()
    XCTAssertEqual(config.repository.readiness, .notReady)
    let readiness = await config.waitForReadiness(timeoutInSeconds: 5)
    XCTAssertEqual(readiness, .ready)
    guard server.requests.count == 2 else {
      return XCTFail("asked \(server.requests.count) times")
    }
    XCTAssertGreaterThan(server.requests[1].at.timeIntervalSince(server.requests[0].at), 0.9)
    config.close()
  }

  // MARK: one user

  func testAnotherUserIsRefused() async throws {
    for (mode, start) in modes {
      for (owner, others) in [("ling", ["orm", "Ling", "", nil]), (nil, ["ling"])] as [(String?, [String?])] {
        let server = try TestServer { _, _, exchange in self.answer(exchange, streaming: mode == "streaming") }
        let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
        try start(config)
        let context = config.newContext()
        if let owner = owner { context.user(owner) }
        await context.build()
        for other in others {
          context.clear().attribute("plan", "tofu")
          if let other = other { context.user(other) }
          await context.build()
          XCTAssertEqual(server.requests.count, 1, "\(mode) \(other ?? "none")")
          XCTAssertEqual(context.readiness, .ready, mode)
          XCTAssertEqual(context.string("orm"), "sirilak", mode)
          XCTAssertEqual(context.attr("userkey"), owner.map { [$0] }, mode)
          XCTAssertNil(context.attr("plan"), mode)
        }
        // no key and an empty one are the same user, and the rest of what they are may change
        if owner == nil { context.user("") }
        await context.attribute("plan", "tofu").build()
        XCTAssertEqual(server.requests.count, 2, mode)
        XCTAssertEqual(context.readiness, .ready, mode)
        config.close()
      }
    }
    let message = AnotherUserError().localizedDescription
    XCTAssertTrue(message.contains("Close this one and create a new one"))

    // they look the same, but FeatureHub would not say they are
    let context = ServerEvalFeatureContext(Repository(), ClosedForTest())
    _ = try context.user("caf\u{e9}").queue()
    XCTAssertThrowsError(try context.user("cafe\u{301}").queue())
  }

  private final class ClosedForTest: EdgeService {
    func poll() async {}
    func context_change(_ newHeader: String) async {}
    func close() {}
  }

  /// it connects in the background, maybe before the application has said who the user is
  func testStartingDoesntDecideWhoTheUserIs() async throws {
    let server = try TestServer { _, _, exchange in self.answer(exchange, streaming: false) }
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"])
    let context = config.start()
    await waitUntil { context.readiness == .ready }
    await context.user("ling").build()
    XCTAssertEqual(server.requests.map { $0.headers["x-featurehub"] }, [nil, "userkey=ling"])
    await context.user("orm").build()
    XCTAssertEqual(server.requests.count, 2)
    config.close()
  }

  func testAClientEvaluatedKeyIsForAnyNumberOfUsers() async throws {
    let server = try TestServer { _, _, exchange in self.answer(exchange, streaming: false) }
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling*orm"])
    let context = config.newContext()
    for user in ["ling", "orm"] {
      await context.user(user).build()
      XCTAssertEqual(context.attr("userkey"), [user])
    }
    config.close()
  }
}

private extension ClientContext {
  func queue() throws -> Task<Void, Never>? {
    try (self as? ServerEvalFeatureContext)?.queueContextChange()
  }
}
