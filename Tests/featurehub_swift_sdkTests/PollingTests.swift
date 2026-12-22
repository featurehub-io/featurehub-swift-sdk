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

    await edge.context_change("userkey=ling")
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
    await edge.context_change("userkey=orm")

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
    await edge.context_change("userkey=orm")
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
    let ctx = await config.newContext().user("ling").build()
    await ctx.user("orm").build()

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
    let ctx = await config.newContext().user("ling").build()
    ctx.user("orm")
    let first = Task { await ctx.build() }
    await waitUntil { server.requests.count == 2 }
    await ctx.build()
    XCTAssertEqual(ctx.string("orm"), "userkey=orm")
    _ = await first.value
    await ctx.build()
    XCTAssertEqual(server.requests.count, 2)
  }

  func testAskingForAContextAgainAfterItFailedMakesANewRequest() async throws {
    let server = try TestServer { _, count, exchange in
      exchange.respond(count == 1 ? 500 : 200, "[\(environment(feature("orm", "\"\(count)\"")))]")
    }
    let config = try EdgeFeatureHubConfig(server.url, ["uni/ling"]).passivePolling(0)
    let ctx = await config.newContext().user("ling").build()
    await ctx.user("orm").build()
    XCTAssertEqual(ctx.string("orm"), "0")
    XCTAssertEqual(ctx.readiness, .stalled)
    await pause(0.2)
    XCTAssertEqual(server.requests.count, 2)

    await ctx.build()
    XCTAssertEqual(ctx.string("orm"), "2")
    XCTAssertEqual(ctx.readiness, .ready)
    XCTAssertEqual(server.requests.count, 3)
  }
}
