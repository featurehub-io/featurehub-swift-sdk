import AnyCodable
import Foundation
import XCTest
@testable import featurehub_swift_sdk

final class StreamingTests: XCTestCase {
  // so that a connection which works doesn't have to last for 10 seconds
  private let short: TimeInterval = 0.2

  private func edge(_ server: TestServer, _ key: String = "default/uni/ling*orm", maximumAttempts: Int? = nil, serverErrorDelay: TimeInterval = 0.1,
                    headers: [String: String] = [:]) -> (Repository, StreamingEdge) {
    let repo = Repository()
    let policy = ReconnectPolicy(networkErrorDelay: 0.1, serverErrorDelay: serverErrorDelay, backoffMultiplier: 2, maximumDelay: 0.4, maximumAttempts: maximumAttempts)
    return (repo, StreamingEdge(repo, host: server.url, apiKey: key, options: HTTPOptions(headers: headers), policy: policy, shortConnection: short))
  }

  private func quiet(_ exchange: TestServer.Exchange, _ block: @escaping () -> Void) {
    DispatchQueue.global().asyncAfter(deadline: .now() + short + 0.15, execute: block)
  }

  func testChangesArriveAsTheyAreMade() async throws {
    let server = try TestServer { _, _, exchange in
      exchange.stream()
      exchange.event("ack", #"{"status":"discover"}"#)
      exchange.event("features", "[\(feature("pastry", "\"mango\"")),\(feature("orm", "\"x\""))]", id: "1")
      exchange.event("ack", "\"❤️\"")
      exchange.event("config", "{}")
      exchange.event("config", "\"edge.stale\"")
      exchange.event("feature", feature("pastry", "\"durian\"", version: 2))
      exchange.event("delete_feature", #"{"key":"orm"}"#)
    }
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling*orm"]).streaming().headers(["x-shop": "omu", "Last-Event-ID": "9"])
    let ctx = config.start()
    await waitUntil { ctx.string("pastry") == "durian" && ctx.exists("orm") == false }
    XCTAssertEqual(ctx.readiness, .ready)
    XCTAssertFalse(config.environmentStale)
    let request = server.requests[0]
    XCTAssertEqual(request.target, "/features/default/uni/ling*orm?contextSha=0&sdk_version=2")
    XCTAssertEqual(request.headers["x-shop"], "omu")
    XCTAssertEqual(request.headers["accept"], "text/event-stream")
    XCTAssertNil(request.headers["last-event-id"])
    XCTAssertNil(request.headers["x-featurehub"])
    config.close()
  }

  func testAnUnchangedReconnectionIsNotAFailure() async throws {
    let server = try TestServer { [self] _, count, exchange in
      exchange.stream()
      if count == 0 { exchange.event("features", "[\(feature("orm", "1", type: "NUMBER"))]", id: "etag//1") }
      quiet(exchange) {
        exchange.event("bye")
        exchange.close()
      }
    }
    let (repo, edge) = edge(server, maximumAttempts: 2)
    let seen = Recorder<Readiness>()
    repo.addReadinessListener(seen.add)
    await edge.poll()
    await waitUntil(8) { server.requests.count == 5 }
    edge.close()
    XCTAssertEqual(server.requests.map { $0.headers["last-event-id"] }, [nil] + Array(repeating: "etag//1", count: 4))
    XCTAssertEqual(repo.feature("orm").number, 1)
    XCTAssertEqual(seen.values, [.notReady, .ready])
    XCTAssertFalse(repo.connectionFailed)
  }

  /// a cache that doesn't understand event streams replays one that has already ended
  func testShortConnectionsAreFailures() async throws {
    let server = try TestServer { _, _, exchange in
      exchange.stream()
      exchange.event("features", "[\(feature("orm", "1", type: "NUMBER"))]")
      exchange.event("bye")
      exchange.close()
    }
    let (repo, edge) = edge(server, maximumAttempts: 3)
    await edge.poll()
    await waitUntil { repo.connectionFailed }
    await pause(0.5)
    XCTAssertEqual(server.requests.count, 3)
    XCTAssertEqual(repo.feature("orm").number, 1)
    XCTAssertEqual(repo.readiness, .stalled)
    let times = server.requests.map { $0.at }
    XCTAssertGreaterThan(times[2].timeIntervalSince(times[1]), times[1].timeIntervalSince(times[0]))
  }

  func testAny4xxIsPermanentAndOthersAreNot() async throws {
    for (status, permanent) in [(400, true), (404, true), (429, true), (500, false), (503, false), (304, false)] {
      let server = try TestServer { _, _, exchange in exchange.respond(status) }
      let (repo, edge) = edge(server)
      await edge.poll()
      await waitUntil { permanent ? repo.connectionFailed : server.requests.count >= 3 }
      await pause(0.3)
      XCTAssertEqual(repo.readiness, permanent ? .failed : .notReady, "\(status)")
      if permanent { XCTAssertEqual(server.requests.count, 1, "\(status)") }
      edge.close()
    }
  }

  func testOnlyAnEventStreamIsOne() async throws {
    let server = try TestServer { _, count, exchange in
      if count < 2 {
        exchange.respond(200, "<html/>", ["Content-Type": "text/html"])
      } else { // without saying what it is
        exchange.stream([:])
        exchange.event("features", "[" + feature("orm", "\"\(String(repeating: "x", count: 2000))\"") + "]")
      }
    }
    let (repo, edge) = edge(server, serverErrorDelay: 60)
    await edge.poll()
    await waitUntil { repo.readiness == .ready }
    XCTAssertEqual(server.requests.count, 3)
    edge.close()
  }

  func testAStaleEnvironmentIsNotReconnectedTo() async throws {
    for value in ["true", "false", "null"] {
      let server = try TestServer { _, _, exchange in
        exchange.stream()
        exchange.event("features", "[\(feature("orm", "1", type: "NUMBER"))]")
        exchange.event("config", #"{"edge.stale":\#(value)}"#)
      }
      let (repo, edge) = edge(server)
      await edge.poll()
      await waitUntil { repo.environmentStale }
      await pause(0.3)
      XCTAssertEqual(server.requests.count, 1)
      XCTAssertEqual(repo.readiness, .stalled)
      XCTAssertEqual(repo.feature("orm").number, 1)
      XCTAssertFalse(repo.connectionFailed)
    }
  }

  func testAFailureEventIsPermanent() async throws {
    let server = try TestServer { _, _, exchange in
      exchange.stream()
      exchange.event("failure", "{}")
    }
    let (repo, edge) = edge(server)
    await edge.poll()
    await waitUntil { repo.readiness == .failed }
    await pause(0.3)
    XCTAssertEqual(server.requests.count, 1)
  }

  func testANewContextGetsItsOwnFeatures() async throws {
    let server = try TestServer { request, _, exchange in
      exchange.stream()
      exchange.event("features", "[\(feature("who", "\"\(request.headers["x-featurehub"] ?? "")\""))]", id: "1")
    }
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"]).streaming()
    let ctx = await config.newContext().user("ling").build()
    XCTAssertEqual(ctx.string("who"), "userkey=ling")
    await ctx.user("orm").build()
    XCTAssertEqual(ctx.string("who"), "userkey=orm")
    XCTAssertEqual(ctx.readiness, .ready)
    XCTAssertEqual(server.requests.map { $0.headers["last-event-id"] }, [nil, nil])
    XCTAssertEqual(server.requests[1].target, "/features/default/uni/ling?contextSha=\(EvaluationAttributes.contextSha("userkey=orm"))&sdk_version=2")
    config.close()
  }

  /// if FeatureHub thought we had an event we couldn't read it would never send the change again
  func testAnUnreadableEventIsAskedForAgain() async throws {
    for bad in [("feature", #"{"id":"orm-id","key":"or"#), ("feature", "[]"), ("delete_feature", "\"tofu\""), ("features", "{}"), ("feature", "")] {
      let server = try TestServer { [self] _, count, exchange in
        exchange.stream()
        if count < 2 {
          exchange.event("features", "[\(feature("orm", "\(count)", version: count + 1, type: "NUMBER"))]", id: "set\(count)")
        }
        if count == 0 {
          exchange.event(bad.0, bad.1, id: "bad")
          exchange.event("feature", feature("chago", "1", type: "NUMBER"), id: "good")
        }
        quiet(exchange) { exchange.close() }
      }
      let (repo, edge) = edge(server)
      await edge.poll()
      await waitUntil { server.requests.count == 3 }
      edge.close()
      XCTAssertEqual(server.requests.map { $0.headers["last-event-id"] }, [nil, nil, "set1"], bad.0)
      XCTAssertEqual(repo.feature("orm").number, 1)
    }
  }

  func testAnEventWithAFeatureWeCantUseHasStillBeenReceived() async throws {
    let server = try TestServer { [self] _, count, exchange in
      exchange.stream()
      if count == 0 {
        exchange.event("features", "[\(feature("orm", "1", type: "NUMBER"))]", id: "1")
        exchange.event("feature", #"{"id":"tofu-id","key":"tofu","type":"STRING"}"#, id: "2")
      }
      quiet(exchange) { exchange.close() }
    }
    let (_, edge) = edge(server)
    await edge.poll()
    await waitUntil { server.requests.count == 2 }
    edge.close()
    XCTAssertEqual(server.requests.map { $0.headers["last-event-id"] }, [nil, "2"])
  }

  func testDelays() {
    let policy = ReconnectPolicy()
    XCTAssertEqual((1...8).map { policy.delay(failures: $0, serverError: false, serverRetry: nil) }, [3, 6, 12, 24, 48, 96, 192, 300])
    XCTAssertEqual((0...4).map { policy.delay(failures: $0, serverError: true, serverRetry: 1) }, [30, 30, 60, 120, 240])
    XCTAssertEqual(policy.delay(failures: 1, serverError: false, serverRetry: 0.01), 1)
    XCTAssertEqual(ReconnectPolicy(networkErrorDelay: 0, maximumDelay: 0).delay(failures: 1, serverError: false, serverRetry: nil), 0.1)
    XCTAssertEqual([200, 304, 400, 429, 500].map(policy.shouldRetryStatus), [true, true, false, false, true])
    XCTAssertGreaterThan(StreamingEdge.defaultReadTimeout, 300)
  }

  func testEventsAreReadHoweverTheyAreSplitUp() {
    let text = "\u{feff}: comment\r\nevent: feature\r\ndata: กรณ์นภัส\r\ndata:two\r\nid: 5\r\nretry: 2500\r\n\r\nevent: bye\n\nid: 6\rdata\r\rretry: x\nevent: cut off"
    for size in [1, 3, 7, 1000] {
      var parser = EventStreamParser()
      var events: [ServerSentEvent] = []
      let bytes = Array(text.utf8)
      for start in stride(from: 0, to: bytes.count, by: size) {
        parser.feed(bytes[start..<min(start + size, bytes.count)]) { events.append($1) }
      }
      XCTAssertEqual(events, [ServerSentEvent(name: "feature", data: "กรณ์นภัส\ntwo"), ServerSentEvent(name: "bye", data: ""),
        ServerSentEvent(name: "message", data: "")])
      XCTAssertEqual(parser.lastEventId, "6")
      XCTAssertEqual(parser.retry, 2.5)
    }
  }

  func testStreamingNeedsOneKey() throws {
    XCTAssertThrowsError(try EdgeFeatureHubConfig("http://localhost", ["omu/a", "omu/b"]).streaming())
    XCTAssertThrowsError(try EdgeFeatureHubConfig(featuresUrl: "http://localhost/features").streaming())
  }
}
