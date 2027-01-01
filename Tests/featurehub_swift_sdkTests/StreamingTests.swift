import AnyCodable
import Foundation
import XCTest
@testable @_spi(FeatureHub) import featurehub_swift_sdk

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
    await waitUntil { seen.values == [.notReady] }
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
    let ctx = try await config.newContext().user("ling").attribute("plan", "always-wonder").build()
    XCTAssertEqual(ctx.string("who"), "plan=always-wonder,userkey=ling")
    try await ctx.user("ling").attribute("plan", "keep-silent").build()
    XCTAssertEqual(ctx.string("who"), "plan=keep-silent,userkey=ling")
    XCTAssertEqual(ctx.readiness, .ready)
    XCTAssertEqual(server.requests.map { $0.headers["last-event-id"] }, [nil, nil])
    XCTAssertEqual(server.requests[1].target, "/features/default/uni/ling?contextSha=\(EvaluationAttributes.contextSha("plan=keep-silent,userkey=ling"))&sdk_version=2")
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

  /// what arrives before all of the new context's features isn't used, so we can't say that we have it
  func testNothingIsSaidToBeReceivedBeforeAContextsFeatures() async throws {
    for (name, data) in [("feature", feature("orm", "2", version: 2, type: "NUMBER")), ("delete_feature", feature("orm", "1", type: "NUMBER")), ("ack", "{}")] {
      let server = try TestServer { request, count, exchange in
        exchange.stream()
        if count == 1 {
          exchange.event(name, data, id: "early")
          DispatchQueue.global().asyncAfter(deadline: .now() + 0.1) { exchange.close() }
        } else {
          exchange.event("features", "[\(feature("orm", "1", type: "NUMBER"))]", id: "all")
        }
      }
      let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"]).streaming(reconnectPolicy: ReconnectPolicy(networkErrorDelay: 0.1))
      let context = try await config.newContext().user("ling").attribute("plan", "always-wonder").build()
      _ = context.attribute("plan", "keep-silent")
      let changing = Task { try await context.build() }
      await waitUntil { server.requests.count == 3 && context.readiness == .ready }
      _ = try await changing.value
      XCTAssertEqual(server.requests.map { $0.headers["last-event-id"] }, [nil, nil, nil], name)
      XCTAssertEqual(context.number("orm"), 1, name)
      config.close()
    }
  }

  /// it would be without the context, which is about to connect with it
  func testUsingAFeatureWhileTheContextIsOnItsWayDoesntConnect() async throws {
    let server = try TestServer { _, _, exchange in exchange.stream() }
    let (_, edge) = edge(server)
    edge.contextChangeQueued()
    await edge.poll()
    await pause(0.1)
    XCTAssertEqual(server.requests.count, 0)
    let changing = Task { await edge.context_change("userkey=ling") }
    await waitUntil { !server.requests.isEmpty }
    await pause(0.1)
    edge.close()
    await changing.value
    XCTAssertEqual(server.requests.map { $0.headers["x-featurehub"] }, ["userkey=ling"])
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

  func testBuildingAContextOnlyWaitsSoLongForAQuietStream() async throws {
    let release = DispatchSemaphore(value: 0)
    let server = try TestServer { _, _, exchange in
      exchange.stream()
      exchange.event("ack", "{}")
      DispatchQueue.global().async {
        release.wait()
        exchange.event("features", "[\(feature("tofu", "\"char-siu\""))]", id: "1")
      }
    }
    let repo = Repository()
    let edge = StreamingEdge(repo, host: server.url, apiKey: "default/uni/ling", options: HTTPOptions(), policy: ReconnectPolicy(), contextTimeout: 0.5)
    let context = ServerEvalFeatureContext(repo, edge)
    let began = Date()
    try await context.user("ling").build()
    XCTAssertEqual(Date().timeIntervalSince(began), 0.5, accuracy: 0.3)
    XCTAssertEqual(context.readiness, .notReady)

    release.signal() // late, but still used
    await waitUntil { context.string("tofu") == "char-siu" }
    XCTAssertEqual(context.readiness, .ready)
    XCTAssertEqual(server.requests.count, 1)
    edge.close()
  }

  /// FeatureHub can be silent for minutes, and closing mustn't wait for it to say something
  func testClosingAQuietStreamEndsItStraightAway() async throws {
    // where it is closed from, and whether the server has answered by then
    for (place, answers) in [("outside", true), ("outside", false), ("feature listener", true), ("readiness listener", true)] {
      let dropped = Recorder<Date>()
      let server = try TestServer { _, _, exchange in
        exchange.whenDropped { dropped.add(Date()) }
        if answers {
          exchange.stream()
          exchange.event("features", "[\(feature("kwong-pastry", "\"mango\""))]", id: "1")
        }
      }
      let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling*orm"]).streaming()
      // when closing started and how long it took
      let closed = Recorder<(Date, TimeInterval)>()
      let close = {
        let start = Date()
        config.close()
        closed.add((start, Date().timeIntervalSince(start)))
      }
      if place == "feature listener" { config.repository.feature("kwong-pastry").addListener { _ in close() } }
      if place == "readiness listener" { config.repository.addReadinessListener { if $0 == .ready { close() } } }

      _ = config.newContext()
      if place == "outside" {
        await waitUntil { answers ? config.repository.readiness == .ready : server.requests.count == 1 }
        await pause(0.3)
        XCTAssertEqual(dropped.values.count, 0, "\(place) \(answers)")
        close()
      }
      await waitUntil { closed.values.count == 1 && dropped.values.count == 1 }
      let (start, took) = try XCTUnwrap(closed.values.first)
      let end = try XCTUnwrap(dropped.values.first)
      XCTAssertLessThan(took, 0.5, "\(place) \(answers)")
      XCTAssertLessThan(end.timeIntervalSince(start), 1, "\(place) \(answers)")
      await pause(0.3)
      XCTAssertEqual(server.requests.count, 1, "\(place) \(answers)")
    }
  }

  func testClosingWhileWaitingToRetryConnectsNoMore() async throws {
    for status in [200, 503] {
      let server = try TestServer { _, _, exchange in
        if status == 200 { // it is dropped
          exchange.stream()
          exchange.close()
        } else {
          exchange.respond(status)
        }
      }
      // both wait for 0.5 seconds
      let policy = ReconnectPolicy(networkErrorDelay: 0.5, serverErrorDelay: 0.5, backoffMultiplier: 1)
      func start() async throws -> EdgeFeatureHubConfig {
        let before = server.requests.count
        let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling*orm"]).streaming(reconnectPolicy: policy)
        _ = config.newContext()
        await waitUntil { server.requests.count == before + 1 }
        await pause(0.2)
        return config
      }
      let closed = try await start()
      closed.close()
      await pause(0.8)
      XCTAssertEqual(server.requests.count, 1, "\(status)")

      // one that isn't closed does retry, so there was something to stop
      let open = try await start()
      await waitUntil { server.requests.count == 3 }
      open.close()
    }
  }

  func testNothingIsLeftReadingAQuietStreamOnceItIsCancelled() async throws {
    let server = try TestServer { _, _, exchange in
      exchange.stream()
      exchange.event("ack", "{}")
    }
    let read = Recorder<Data>()
    let queue = DispatchQueue(label: "ormkorn")
    var connection: EventStreamConnection? = EventStreamConnection(URLRequest(url: URL(string: server.url)!), configuration: .ephemeral,
      readTimeout: 360, queue: queue, onData: read.add, onEnd: { _ in })
    weak var left = connection
    await waitUntil { !read.values.isEmpty }
    queue.sync { connection?.cancel() }
    connection = nil
    // the session keeps it for as long as it is reading
    await waitUntil { left == nil }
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

  /// the context changed before the old one was rejected, which says nothing about the new one
  func testTheEndOfTheOldContextIsNotThatOfTheNew() async throws {
    for answer in ["403", "failure", "edge.stale"] {
      let late = OneShot()
      let server = try TestServer { request, _, exchange in
        if request.headers["x-featurehub"] == "plan=always-wonder,userkey=ling" {
          Task {
            await late.wait()
            if answer == "403" { return exchange.respond(403) }
            exchange.stream()
            answer == "failure" ? exchange.event("failure") : exchange.event("config", #"{"edge.stale":true}"#)
          }
        } else {
          exchange.stream()
          exchange.event("features", "[\(feature("who", "\"new\""))]")
        }
      }
      let (repo, edge) = edge(server, "default/uni/ling")
      let first = Task { await edge.context_change("plan=always-wonder,userkey=ling") }
      await waitUntil { server.requests.count == 1 }
      edge.contextChangeQueued()
      late.fire()
      await first.value
      await pause(0.3)
      XCTAssertEqual(server.requests.count, 1, answer) // the change makes the next one
      await edge.context_change("plan=keep-silent,userkey=ling")
      XCTAssertEqual(repo.feature("who").string, "new", answer)
      XCTAssertEqual(server.requests.count, 2, answer)
      XCTAssertFalse(repo.connectionFailed, answer)
      XCTAssertFalse(repo.environmentStale, answer)
      edge.close()
    }
  }
}
