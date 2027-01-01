import Combine
import Foundation
import OpenFeature
import XCTest
@testable import FeatureHubOpenFeature
@_spi(FeatureHub) @testable import featurehub_swift_sdk

/// answers when the test says so
private final class Source: EdgeService {
  let target: FeatureSourceTarget
  private let lock = NSLock()
  private var _contexts: [String] = []
  private var _closed = false
  var onContext: ((Source, String) -> Void)?

  init(_ target: FeatureSourceTarget) { self.target = target }

  var contexts: [String] { lock.synchronized { _contexts } }
  var closed: Bool { lock.synchronized { _closed } }
  func poll() async {}
  func context_change(_ header: String) async {
    lock.synchronized { _contexts.append(header) }
    onContext?(self, header)
  }
  func close() { lock.synchronized { _closed = true } }

  func send(_ features: FeatureState...) {
    target.receiver.receive(features: features, source: FeatureSource.featureHub)
  }
}

private func made(_ key: String, _ value: Any?, _ type: FeatureValueType = .string, version: Int64 = 1) -> FeatureState {
  FeatureState(featureId: key, key: key, version: version, type: type, value: value.map { .init($0) })
}

private func user(_ key: String, _ attributes: [String: Value] = [:]) -> ImmutableContext {
  ImmutableContext(targetingKey: key, structure: ImmutableStructure(attributes: attributes))
}

/// the one user a server evaluated key is for, whose plan changes
private func on(_ plan: String) -> ImmutableContext {
  user("ling", ["plan": .string(plan)])
}

private struct Always: FeatureValueInterceptor {
  let values: [String: Any]
  func match(_ key: String) -> InterceptorValue? { values[key].map { InterceptorValue($0) } }
}

private final class Plugin: UsagePlugin {
  var events: [UsageEvent] = []
  func send(_ event: UsageEvent) throws { events.append(event) }
}

final class ProviderTests: XCTestCase {
  private var subscriptions: [AnyCancellable] = []

  private final class Events {
    private let lock = NSLock()
    private var all: [String] = []
    func add(_ event: ProviderEvent) {
      let text: String
      switch event {
      case .ready: text = "ready"
      case .error(let details): text = "error \(details?.errorCode.map { "\($0)" } ?? "")"
      case .configurationChanged(let details): text = "changed \(details?.flagsChanged ?? [])"
      case .stale: text = "stale"
      case .reconciling: text = "reconciling"
      case .contextChanged: text = "contextChanged"
      }
      lock.synchronized { all.append(text) }
    }
    var values: [String] { lock.synchronized { all } }
  }

  private func setUp(_ key: String, wait: TimeInterval = 5, onContext: ((Source, String) -> Void)? = nil)
      throws -> (FeatureHubProvider, EdgeFeatureHubConfig, Source, Events) {
    var source: Source!
    let config = try EdgeFeatureHubConfig("http://localhost", [key]).featureSource {
      source = Source($0)
      source.onContext = onContext
      return source
    }
    _ = config.getEdge()
    let provider = FeatureHubProvider(config, waitForReady: wait)
    let events = Events()
    provider.observe().sink { events.add($0) }.store(in: &subscriptions)
    return (provider, config, source, events)
  }

  private func expect(_ events: Events, _ wanted: [String], file: StaticString = #filePath, line: UInt = #line) async {
    let end = Date() + 3
    while events.values.count < wanted.count && Date() < end { try? await Task.sleep(nanoseconds: 5_000_000) }
    try? await Task.sleep(nanoseconds: 50_000_000) // and nothing more
    XCTAssertEqual(events.values, wanted, file: file, line: line)
  }

  private func assertThrows<T>(_ code: ErrorCode, file: StaticString = #filePath, line: UInt = #line, _ block: () throws -> T) {
    XCTAssertThrowsError(try block(), file: file, line: line) { XCTAssertEqual(($0 as? OpenFeatureError)?.errorCode(), code, file: file, line: line) }
  }

  // MARK: resolution

  private func started(_ features: [FeatureState], intercept: [String: Any] = [:]) async throws -> FeatureHubProvider {
    let (provider, config, source, _) = try setUp("omu/ling*orm")
    config.repository.registerFeatureValueInterceptor(allowOverrideLock: true, interceptor: Always(values: intercept))
    source.target.receiver.receive(features: features, source: FeatureSource.featureHub)
    await provider.initialize(initialContext: nil).value
    return provider
  }

  func testTheSpecificationsVectors() async throws {
    var fromServer = made("server", "durian")
    fromServer.v = "omu-co"
    let provider = try await started([made("none", nil), made("text", "x"), made("flag", false, .boolean), made("num", 1, .number),
      made("fraction", 1.5, .number), made("bad", "{not json", .json), made("list", "[1]", .json), made("whole", 3.0, .number),
      made("big", Int64.max, .number), made("object", #"{"shop":"omu&co","open":true,"n":[1,2.5,null]}"#, .json), fromServer],
      intercept: ["flag": "true", "num": "7", "unknown": "kwong pastry"])

    assertThrows(.flagNotFound) { try provider.getStringEvaluation(key: "unknown", defaultValue: "always wonder", context: nil) }

    let none = try provider.getStringEvaluation(key: "none", defaultValue: "always wonder", context: nil)
    XCTAssertEqual([none.value, none.reason, none.variant], ["always wonder", "DISABLED", nil])

    let wrong = try provider.getBooleanEvaluation(key: "text", defaultValue: false, context: nil)
    XCTAssertEqual(wrong.errorCode, .typeMismatch)
    XCTAssertEqual(wrong.reason, "ERROR")
    XCTAssertEqual(wrong.flagMetadata["featureType"], .string("STRING"))
    // the type is looked at before whether there is a value
    XCTAssertEqual(try provider.getBooleanEvaluation(key: "none", defaultValue: false, context: nil).errorCode, .typeMismatch)

    let flag = try provider.getBooleanEvaluation(key: "flag", defaultValue: false, context: nil)
    XCTAssertTrue(flag.value)
    XCTAssertEqual(flag.reason, "STATIC")
    XCTAssertEqual(try provider.getIntegerEvaluation(key: "num", defaultValue: 0, context: nil).value, 7)
    XCTAssertEqual(try provider.getIntegerEvaluation(key: "whole", defaultValue: 0, context: nil).value, 3)
    XCTAssertEqual(try provider.getIntegerEvaluation(key: "big", defaultValue: 0, context: nil).value, Int64.max)
    XCTAssertEqual(try provider.getIntegerEvaluation(key: "fraction", defaultValue: 0, context: nil).errorCode, .typeMismatch)
    XCTAssertEqual(try provider.getDoubleEvaluation(key: "fraction", defaultValue: 0, context: nil).value, 1.5)

    XCTAssertEqual(try provider.getObjectEvaluation(key: "bad", defaultValue: .null, context: nil).errorCode, .parseError)
    XCTAssertEqual(try provider.getObjectEvaluation(key: "list", defaultValue: .null, context: nil).errorCode, .typeMismatch)
    XCTAssertEqual(try provider.getObjectEvaluation(key: "object", defaultValue: .null, context: nil).value,
      .structure(["shop": .string("omu&co"), "open": .boolean(true), "n": .list([.integer(1), .double(2.5), .null])]))

    let server = try provider.getStringEvaluation(key: "server", defaultValue: "", context: nil)
    XCTAssertEqual([server.value, server.reason, server.variant], ["durian", "TARGETING_MATCH", "omu-co"])
  }

  func testStrategiesAreEvaluatedForEachContext() async throws {
    let json = #"{"id":"p","key":"pastry","version":4,"type":"STRING","value":"plain","fp":{"shop":"omu&co","featureVersion":"99"},"strategies":[{"id":"chago","value":"mango","attributes":[{"conditional":"NOT_EQUALS","fieldName":"country","values":["thailand"],"type":"STRING"}]},{"id":"none","attributes":[{"conditional":"EQUALS","fieldName":"userkey","values":["fiona"],"type":"STRING"}]},{"id":"omu-co","value":"durian","percentage":1000000,"attributes":[]}]}"#
    let provider = try await started([try JSONDecoder().decode(FeatureState.self, from: Data(json.utf8))])
    func evaluate(_ context: EvaluationContext) throws -> ProviderEvaluation<String> {
      try provider.getStringEvaluation(key: "pastry", defaultValue: "default", context: context)
    }
    let split = try evaluate(user("lingling", ["country": .string("thailand")]))
    XCTAssertEqual([split.value, split.reason, split.variant], ["durian", "SPLIT", "omu-co"])
    let match = try evaluate(user("orm", ["country": .string("new_zealand")]))
    XCTAssertEqual([match.value, match.reason, match.variant], ["mango", "TARGETING_MATCH", "chago"])
    let empty = try evaluate(user("fiona", ["country": .string("thailand")]))
    XCTAssertEqual([empty.value, empty.reason, empty.variant], ["default", "DISABLED", "none"])
    XCTAssertEqual(match.flagMetadata, ["shop": .string("omu&co"), "featureVersion": .integer(4), "featureType": .string("STRING")])

    assertThrows(.invalidContext) { try evaluate(user("orm", ["shop": .structure(["nested": .boolean(true)])])) }
  }

  // MARK: starting

  func testNothingIsResolvedBeforeItIsReady() async throws {
    let (provider, _, source, events) = try setUp("omu/ling*orm", wait: 0.2)
    assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "orm", defaultValue: "", context: nil) }
    await provider.initialize(initialContext: nil).value
    XCTAssertEqual(provider.status, .error)
    assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "orm", defaultValue: "", context: nil) }

    source.send(made("orm", "x"))
    await expect(events, ["error general", "ready"])
    XCTAssertEqual(try provider.getStringEvaluation(key: "orm", defaultValue: "", context: nil).value, "x")
  }

  func testARejectedConnectionIsFatal() async throws {
    let (provider, _, source, events) = try setUp("omu/ling*orm")
    source.target.receiver.receiveFailure()
    await provider.initialize(initialContext: nil).value
    XCTAssertEqual(provider.status, .fatal)
    assertThrows(.providerFatal) { try provider.getStringEvaluation(key: "orm", defaultValue: "", context: nil) }
    await expect(events, ["error providerFatal"])
  }

  /// nothing more is asked for once the connection was rejected, so a new plan has nothing to wait for
  func testAPlanThatChangesWhileFatalChangesNothing() async throws {
    let (provider, _, source, events) = try setUp("omu/ling", onContext: { source, _ in source.target.receiver.receiveFailure() })
    await provider.initialize(initialContext: on("free")).value
    let began = Date()
    for plan in ["paid", "free"] {
      await provider.onContextSet(oldContext: nil, newContext: on(plan)).value
      XCTAssertEqual(provider.status, .fatal)
      assertThrows(.providerFatal) { try provider.getStringEvaluation(key: "orm", defaultValue: "", context: on(plan)) }
    }
    XCTAssertLessThan(Date().timeIntervalSince(began), 1)
    await expect(events, ["error providerFatal"])
    XCTAssertEqual(source.contexts, ["plan=free,userkey=ling"])
  }

  func testStoppingWithTheFirstFeaturesIsReadyThenStale() async throws {
    let (provider, _, source, events) = try setUp("omu/ling*orm")
    source.send(made("orm", "x"))
    source.target.receiver.markEnvironmentStale()
    await provider.initialize(initialContext: nil).value
    XCTAssertEqual(try provider.getStringEvaluation(key: "orm", defaultValue: "", context: nil).reason, "STATIC")
    source.target.receiver.receiveFailure()
    await expect(events, ["ready", "stale"])
    XCTAssertEqual(provider.status, .stale)
  }

  func testChangesAreReported() async throws {
    let (provider, _, source, events) = try setUp("omu/ling*orm")
    source.send(made("a", "1"), made("b", "1"), made("c", "1"))
    await provider.initialize(initialContext: nil).value
    source.send(made("a", "2", version: 2), made("b", "1"), made("d", "1"))
    await expect(events, ["ready", "changed [\"a\", \"c\", \"d\"]"])
  }

  func testADeletionIsReported() async throws {
    let (provider, _, source, events) = try setUp("omu/ling*orm")
    source.send(made("chago", "1"), made("tofu", "1"))
    await provider.initialize(initialContext: nil).value
    source.target.receiver.receive(deleted: made("chago", "1", version: 2), source: FeatureSource.featureHub)
    await expect(events, ["ready", "changed [\"chago\"]"])
    assertThrows(.flagNotFound) { try provider.getStringEvaluation(key: "chago", defaultValue: "", context: nil) }
  }

  func testChangesWithoutANewVersionAreReported() async throws {
    let (provider, _, source, events) = try setUp("omu/ling", onContext: { source, _ in
      source.send(made("pastry", "mango"), made("tofu", "x"), made("uni", "x"), made("chago", "x"))
    })
    await provider.initialize(initialContext: user("orm")).value

    // a date strategy has started to match, say
    var locked = made("tofu", "x")
    locked.l = true
    var strategy = made("uni", "x")
    strategy.v = "omu-co"
    let now = [made("pastry", "durian"), locked, strategy, made("chago", "x")]
    source.target.receiver.receive(features: now, source: FeatureSource.featureHub)
    await expect(events, ["ready", "changed [\"pastry\", \"tofu\", \"uni\"]"])
    source.target.receiver.receive(features: now, source: FeatureSource.featureHub)
    source.send(made("pastry", "older", version: 0), locked, strategy, made("chago", "x"))
    await expect(events, ["ready", "changed [\"pastry\", \"tofu\", \"uni\"]"])
  }

  func testAContextChangesValuesAreNotReportedAsChanges() async throws {
    let (provider, _, _, events) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
    await provider.initialize(initialContext: on("always-wonder")).value
    await provider.onContextSet(oldContext: nil, newContext: on("keep-silent")).value
    await expect(events, ["ready", "reconciling", "contextChanged"])
  }

  func testAPassiveProviderRecoversFromAnOutageAtTheStart() async throws {
    let answers = FirstUnavailable.self
    answers.reset()
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [answers]
    let config = try EdgeFeatureHubConfig("http://omu.invalid", ["omu/ling*orm"]).sessionConfiguration(configuration).passivePolling(60)
    let provider = FeatureHubProvider(config, waitForReady: 0.3)
    await provider.initialize(initialContext: nil).value
    XCTAssertEqual(provider.status, .error)

    // no more often than the interval
    for _ in 0..<5 {
      assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "orm", defaultValue: "", context: nil) }
      try await Task.sleep(nanoseconds: 20_000_000)
    }
    XCTAssertEqual(answers.requests, 1)

    try XCTUnwrap(config.getEdge() as? UseBasedEdge).ensureCacheExpired()
    assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "orm", defaultValue: "", context: nil) }
    let end = Date() + 3
    while provider.status != .ready && Date() < end { try await Task.sleep(nanoseconds: 5_000_000) }
    XCTAssertEqual(provider.status, .ready)
    XCTAssertEqual(answers.requests, 2)
  }

  func testANewPlanIsAskedForThoughTheFirstNeverHadFeatures() async throws {
    for timedOut in [true, false] {
      let answers = FirstUnavailable.self
      answers.reset()
      let configuration = URLSessionConfiguration.ephemeral
      configuration.protocolClasses = [answers]
      let config = try EdgeFeatureHubConfig("http://omu.invalid", ["omu/ling"]).sessionConfiguration(configuration).passivePolling(60)
      let provider = FeatureHubProvider(config, waitForReady: timedOut ? 1.5 : 5)
      let start = provider.initialize(initialContext: on("free"))
      let end = Date() + 3
      while answers.requests < 1 && Date() < end { try await Task.sleep(nanoseconds: 5_000_000) }
      if timedOut { await start.value }
      XCTAssertEqual(provider.status, timedOut ? .error : .notReady)

      await provider.onContextSet(oldContext: on("free"), newContext: on("paid")).value
      XCTAssertEqual(provider.status, .ready)
      XCTAssertEqual(answers.contexts, ["plan=free,userkey=ling", "plan=paid,userkey=ling"])
      await start.value
      await provider.shutdown().value
    }
  }

  /// a server that is unavailable for the first request
  private final class FirstUnavailable: URLProtocol {
    private static let lock = NSLock()
    private static var asked: [String] = []
    static var contexts: [String] { lock.synchronized { asked } }
    static var requests: Int { contexts.count }
    static func reset() { lock.synchronized { asked = [] } }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}
    override func startLoading() {
      let first: Bool = FirstUnavailable.lock.synchronized {
        FirstUnavailable.asked.append(request.value(forHTTPHeaderField: "x-featurehub") ?? "")
        return FirstUnavailable.asked.count == 1
      }
      client?.urlProtocol(self, didReceive: HTTPURLResponse(url: request.url!, statusCode: first ? 503 : 200, httpVersion: nil, headerFields: nil)!,
        cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: Data("[]".utf8))
      client?.urlProtocolDidFinishLoading(self)
    }
  }

  // MARK: a server evaluated key

  func testAContextChangeWaitsForItsFeatures() async throws {
    let (provider, _, _, events) = try setUp("omu/ling", onContext: { source, header in
      DispatchQueue.global().asyncAfter(deadline: .now() + 0.2) { source.send(made("who", header, version: header.contains("keep-silent") ? 2 : 1)) }
    })
    await provider.initialize(initialContext: on("always-wonder")).value
    func who(_ plan: String) throws -> [String?] {
      let result = try provider.getStringEvaluation(key: "who", defaultValue: "default", context: on(plan))
      return [result.value, result.reason]
    }
    XCTAssertEqual(try who("always-wonder"), ["plan=always-wonder,userkey=ling", "STATIC"])
    // OpenFeature has the new context before we do
    XCTAssertEqual(try who("keep-silent"), ["plan=always-wonder,userkey=ling", "STALE"])

    let change = provider.onContextSet(oldContext: on("always-wonder"), newContext: on("keep-silent"))
    XCTAssertEqual(provider.status, .reconciling)
    XCTAssertEqual(try who("keep-silent"), ["plan=always-wonder,userkey=ling", "STALE"])
    assertThrows(.flagNotFound) { try provider.getStringEvaluation(key: "tofu", defaultValue: "", context: on("keep-silent")) }
    await change.value
    XCTAssertEqual(try who("keep-silent"), ["plan=keep-silent,userkey=ling", "STATIC"])
    await provider.onContextSet(oldContext: nil, newContext: on("keep-silent")).value
    // the features changed too, but that is what a context change is
    await expect(events, ["ready", "reconciling", "contextChanged"])
  }

  /// the config may already have the features of the context as it was before
  func testAnotherContextsFeaturesAreNeverTheInitialOnes() async throws {
    for answer in ["features", "nothing", "failure"] {
      let (provider, config, source, _) = try setUp("omu/ling", wait: 0.3) { source, header in
        if header == "plan=always-wonder,userkey=ling" {
          source.send(made("who", "always-wonder"))
        } else {
          DispatchQueue.global().asyncAfter(deadline: .now() + 0.1) {
            if answer == "features" { source.send(made("who", "keep-silent")) }
            if answer == "failure" { source.target.receiver.receiveFailure() }
          }
        }
      }
      let context = try await config.newContext().user("ling").attribute("plan", "always-wonder").build()
      XCTAssertEqual(context.string("who"), "always-wonder")

      let changed = on("keep-silent")
      let initialised = provider.initialize(initialContext: changed)
      assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "-", context: changed) }
      await initialised.value
      XCTAssertEqual(source.contexts, ["plan=always-wonder,userkey=ling", "plan=keep-silent,userkey=ling"], answer)
      if answer == "features" {
        XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "-", context: changed).value, "keep-silent")
      } else {
        assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "-", context: changed) }
      }
    }
  }

  /// whether the context is set, or it is initialised again, before the first features are here
  func testTheLastContextGivenWhileStartingWins() async throws {
    for again in ["initialised", "set"] {
      // it answers each context in turn, taking its time
      let (provider, config, source, _) = try setUp("omu/ling") { source, header in
        usleep(200_000)
        source.send(made("who", header))
      }
      let (before, changed) = (on("always-wonder"), on("keep-silent"))
      let first = provider.initialize(initialContext: before)
      while source.contexts.isEmpty { await Task.yield() }
      let second = again == "set" ? provider.onContextSet(oldContext: before, newContext: changed) : provider.initialize(initialContext: changed)

      // the first one's features must never be given as the second's
      var seen: Set<String> = []
      let end = Date() + 0.7
      while Date() < end {
        if let result = try? provider.getStringEvaluation(key: "who", defaultValue: "-", context: changed) {
          seen.insert("\(result.value) \(result.reason ?? "")")
        }
        try? await Task.sleep(nanoseconds: 2_000_000)
      }
      XCTAssertEqual(seen, ["plan=keep-silent,userkey=ling STATIC"], again)
      await first.value
      await second.value
      XCTAssertEqual(provider.status, .ready, again)
      XCTAssertEqual(source.contexts.last, "plan=keep-silent,userkey=ling", again)
      XCTAssertEqual(config.repository.readiness, .ready, again)
    }
  }

  func testReadingWhileTheContextChangesNeverGivesAnothersValue() async throws {
    let (provider, _, _, _) = try setUp("omu/ling") { source, header in source.send(made("who", header)) }
    let plans = ["always-wonder", "keep-silent"]
    await provider.initialize(initialContext: on("always-wonder")).value

    let end = Date() + 2
    let wrong = Recorded(), right = Recorded()
    let readers = (0..<8).map { number in
      Task.detached {
        let plan = plans[number % 2]
        let context = on(plan)
        while Date() < end {
          for _ in 0..<100 {
            guard let result = try? provider.getStringEvaluation(key: "who", defaultValue: "-", context: context) else { continue }
            // one that says it is stale may be the previous context's
            if result.reason != "STALE" { (result.value == "plan=\(plan),userkey=ling" ? right : wrong).add() }
          }
          await Task.yield()
        }
      }
    }
    var changes = 0
    while Date() < end {
      changes += 1
      await provider.onContextSet(oldContext: on(plans[(changes + 1) % 2]), newContext: on(plans[changes % 2])).value
    }
    for reader in readers { await reader.value }
    XCTAssertEqual(wrong.count, 0, "of \(right.count), with \(changes) changes")
    XCTAssertGreaterThan(right.count, 1000)
    XCTAssertGreaterThan(changes, 100)
  }

  private final class Recorded: @unchecked Sendable {
    private let lock = NSLock()
    private var total = 0
    func add() { lock.synchronized { total += 1 } }
    var count: Int { lock.synchronized { total } }
  }

  func testFeaturesThatComeAfterTheWaitAreReported() async throws {
    let (provider, _, source, events) = try setUp("omu/ling", wait: 0.3)
    source.send(made("who", "store"))
    source.onContext = { source, header in if header.contains("always-wonder") { source.send(made("who", header)) } }
    await provider.initialize(initialContext: on("always-wonder")).value

    await provider.onContextSet(oldContext: nil, newContext: on("keep-silent")).value
    assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("keep-silent")) }
    source.send(made("who", "late"))
    await expect(events, ["ready", "reconciling", "contextChanged", "changed [\"who\"]"])
    XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("keep-silent")).value, "late")
  }

  func testOnceStoppedOnlyTheContextWithFeaturesHasAny() async throws {
    let (provider, _, source, events) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
    await provider.initialize(initialContext: on("always-wonder")).value
    source.target.receiver.receiveFailure()
    await expect(events, ["ready", "stale"])
    XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("always-wonder")).reason, "STATIC")

    source.onContext = nil
    await provider.onContextSet(oldContext: nil, newContext: on("keep-silent")).value
    assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("keep-silent")) }
    XCTAssertEqual(provider.status, .stale)
    await provider.onContextSet(oldContext: nil, newContext: on("always-wonder")).value
    XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("always-wonder")).value, "plan=always-wonder,userkey=ling")
  }

  func testAStoresFeaturesAreForTheFirstContext() async throws {
    let (provider, _, source, events) = try setUp("omu/ling", wait: 0.3)
    source.target.receiver.receive(features: [made("who", "stored")], source: "char-siu-store")
    await provider.initialize(initialContext: on("always-wonder")).value
    XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("always-wonder")).value, "stored")
    await expect(events, ["ready"])
  }

  func testTheSameContextAgainAsksAgainIfOnlyAStoreHadFeatures() async throws {
    let (provider, config, source, events) = try setUp("omu/ling", onContext: { source, header in
      if source.contexts.count == 2 { source.send(made("who", header, version: 2)) }
    })
    config.repo.receive(features: [made("who", "stored")], source: "char-siu-store")
    await provider.initialize(initialContext: on("free")).value
    await expect(events, ["ready"])
    for _ in 0..<2 {
      await provider.onContextSet(oldContext: on("free"), newContext: on("free")).value
      await expect(events, ["ready", "changed [\"who\"]"])
    }
    XCTAssertEqual(source.contexts, ["plan=free,userkey=ling", "plan=free,userkey=ling"])
    XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("free")).value, "plan=free,userkey=ling")
  }

  func testAListenerThatBlocksDoesNotHoldUpTheProvider() async throws {
    let (provider, config, source, events) = try setUp("omu/ling", wait: 3, onContext: { source, header in
      DispatchQueue.global().asyncAfter(deadline: .now() + 0.1) { source.send(made("who", header)) }
    })
    let (blocked, release) = (OneShot(), DispatchSemaphore(value: 0))
    let listener = config.repository.addReadinessListener { _ in
      blocked.fire()
      release.wait()
    }
    defer {
      listener.cancel() // or its next turn would wait for good
      release.signal()
    }
    await blocked.wait(5)
    let began = Date()
    await provider.initialize(initialContext: on("free")).value
    XCTAssertEqual(provider.status, .ready)
    await provider.onContextSet(oldContext: on("free"), newContext: on("paid")).value
    XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("paid")).value, "plan=paid,userkey=ling")
    XCTAssertLessThan(Date().timeIntervalSince(began), 1)
    source.send(made("who", "tofu", version: 2))
    source.target.receiver.receiveFailure()
    await expect(events, ["ready", "reconciling", "contextChanged", "changed [\"who\"]", "stale"])
  }

  func testAFailureIsReportedWhileAListenerIsBlocked() async throws {
    for (key, features) in [("omu/ling", false), ("omu/ling", true), ("omu/ling*orm", false), ("omu/ling*orm", true)] {
      let (provider, config, source, events) = try setUp(key, wait: 3)
      let (blocked, release) = (OneShot(), DispatchSemaphore(value: 0))
      let listener = config.repository.addReadinessListener { _ in
        blocked.fire()
        release.wait()
      }
      defer {
        listener.cancel() // or its next turn would wait for good
        release.signal()
      }
      await blocked.wait(5)
      let starting = provider.initialize(initialContext: on("free"))
      while key == "omu/ling" && source.contexts.isEmpty { try await Task.sleep(nanoseconds: 5_000_000) }
      if features {
        source.send(made("who", "tofu"))
        await starting.value
      }
      source.target.receiver.receiveFailure()
      await starting.value
      await expect(events, features ? ["ready", "stale"] : ["error providerFatal"])
    }
  }

  /// a store that waits, as it is closed and let go, for another thread that uses the provider
  private final class Waiting: FeatureStore {
    let wait: (String) -> Void
    init(_ wait: @escaping (String) -> Void) { self.wait = wait }
    deinit { wait("let go") }
    func attach(_ target: FeatureStoreTarget) throws {}
    func close() { wait("closed") }
  }

  func testAStoreIsClosedWithNothingLocked() async throws {
    let (provider, config, _, _) = try setUp("omu/ling", onContext: { source, header in source.send(made("who", header)) })
    let lock = NSLock()
    var waited: [String] = []
    config.featureStore(Waiting { what in
      let done = DispatchSemaphore(value: 0)
      Thread.detachNewThread {
        _ = try? provider.getStringEvaluation(key: "who", defaultValue: "", context: on("free"))
        done.signal()
      }
      let result = done.wait(timeout: .now() + 1) == .success
      lock.synchronized { waited.append("\(what) \(result)") }
    })
    await provider.initialize(initialContext: on("free")).value
    await provider.shutdown().value
    XCTAssertEqual(lock.synchronized { waited }, ["closed true", "let go true"])
    // and it is closed from the moment that it is shut down
    XCTAssertTrue(config.isClosed)
  }

  /// nothing is locked while an event is told, so what hears it can wait for another thread that uses the provider
  func testAnEventsSubscriberCanWaitForAnotherThread() async throws {
    for fatal in [false, true] {
      let (provider, _, source, _) = try setUp("omu/ling", onContext: { source, header in
        if !fatal { source.send(made("who", header)) }
      })
      if fatal { source.target.receiver.receiveFailure() }
      let told = expectation(description: "told")
      let once = NSLock()
      provider.observe().sink { event in
        guard once.try() else { return }
        let done = DispatchSemaphore(value: 0)
        Task.detached {
          await provider.onContextSet(oldContext: on("free"), newContext: on("paid")).value
          _ = try? provider.getStringEvaluation(key: "who", defaultValue: "", context: on("paid"))
          await provider.shutdown().value
          done.signal()
        }
        XCTAssertEqual(done.wait(timeout: .now() + 3), .success, "\(fatal)")
        told.fulfill()
      }.store(in: &subscriptions)
      await provider.initialize(initialContext: on("free")).value
      await fulfillment(of: [told], timeout: 5)
    }
  }

  func testAContextThatCantBeSentIsAnError() async throws {
    let bad = user("ling", ["shop": .structure([:])])
    let (provider, _, source, events) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
    await provider.initialize(initialContext: on("always-wonder")).value
    await provider.onContextSet(oldContext: nil, newContext: bad).value
    assertThrows(.invalidContext) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: bad) }
    await provider.onContextSet(oldContext: nil, newContext: on("always-wonder")).value
    await expect(events, ["ready", "error invalidContext", "contextChanged"])
    XCTAssertEqual(source.contexts, ["plan=always-wonder,userkey=ling"])
  }

  private let bad = user("ling", ["shop": .structure([:])])

  /// it hasn't started until there is a context it can send, so what happens then is what happens at the start
  func testStartingWithAContextThatCantBeSent() async throws {
    for answer in ["features", "failure", "nothing"] {
      let (provider, _, source, events) = try setUp("omu/ling", wait: 0.2) { source, header in
        if answer == "features" { source.send(made("who", header)) }
        if answer == "failure" { source.target.receiver.receiveFailure() }
      }
      await provider.initialize(initialContext: bad).value
      assertThrows(.invalidContext) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: bad) }
      XCTAssertEqual(source.contexts, [])
      await provider.onContextSet(oldContext: bad, newContext: on("keep-silent")).value
      switch answer {
      case "features":
        await expect(events, ["error invalidContext", "ready"])
        XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("keep-silent")).value, "plan=keep-silent,userkey=ling")
      case "failure":
        await expect(events, ["error invalidContext", "error providerFatal"])
        assertThrows(.providerFatal) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("keep-silent")) }
      default:
        await expect(events, ["error invalidContext", "error general"])
        source.send(made("who", "late"))
        await expect(events, ["error invalidContext", "error general", "ready"])
      }
    }
  }

  /// the application's context is the bad one, so nothing about the one before it is any news
  func testAContextThatCantBeSentReplacesTheOneOnItsWay() async throws {
    for starting in [true, false] {
      let (provider, _, source, events) = try setUp("omu/ling", wait: 0.3) { source, header in
        if header.contains("tofu") { source.send(made("who", header)) }
      }
      if !starting { await provider.initialize(initialContext: on("tofu")).value }
      let pending = starting ? provider.initialize(initialContext: on("always-wonder")) : provider.onContextSet(oldContext: nil, newContext: on("always-wonder"))
      let before = starting ? [] : ["ready", "reconciling"]
      await expect(events, before)
      await provider.onContextSet(oldContext: nil, newContext: bad).value
      source.send(made("who", "always-wonder"))
      await pending.value
      try await Task.sleep(nanoseconds: 400_000_000) // longer than it waits
      await expect(events, before + ["error invalidContext"])
      XCTAssertEqual(provider.status, .error)

      // its features are here if it is given it again
      await provider.onContextSet(oldContext: nil, newContext: on("always-wonder")).value
      XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("always-wonder")).reason, "STATIC")
      await expect(events, before + ["error invalidContext", starting ? "ready" : "contextChanged"])
    }
  }

  func testWhatHappenedWhileTheContextWasBadIsToldAfterIt() async throws {
    let (provider, _, source, events) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
    await provider.initialize(initialContext: on("always-wonder")).value
    await provider.onContextSet(oldContext: nil, newContext: bad).value
    source.send(made("who", "changed", version: 2))
    source.target.receiver.markEnvironmentStale()
    await expect(events, ["ready", "error invalidContext"])
    await provider.onContextSet(oldContext: nil, newContext: on("always-wonder")).value
    await expect(events, ["ready", "error invalidContext", "contextChanged", "changed [\"who\"]", "stale"])
    XCTAssertEqual(provider.status, .stale)
  }

  func testAskingAgainForTheSameContextDoesntWaitAnyLonger() async throws {
    let (provider, _, source, events) = try setUp("omu/ling", wait: 1, onContext: { source, header in
      if header.contains("always-wonder") { source.send(made("who", header)) }
    })
    await provider.initialize(initialContext: on("always-wonder")).value
    let began = Date()
    let first = provider.onContextSet(oldContext: nil, newContext: on("keep-silent"))
    try await Task.sleep(nanoseconds: 600_000_000)
    let second = provider.onContextSet(oldContext: nil, newContext: on("keep-silent"))
    await first.value
    await second.value
    XCTAssertEqual(Date().timeIntervalSince(began), 1, accuracy: 0.3)
    await expect(events, ["ready", "reconciling", "reconciling", "contextChanged"])

    // once it has given up, asking again is another try
    let retry = Date()
    await provider.onContextSet(oldContext: nil, newContext: on("keep-silent")).value
    XCTAssertEqual(Date().timeIntervalSince(retry), 1, accuracy: 0.3)
    source.send(made("who", "keep-silent"))
  }

  /// a bad context between doesn't give it any longer either, whether it is starting or running
  func testAContextGivenAgainAfterABadOneHasWhatIsLeft() async throws {
    for starting in [true, false] {
      let (provider, _, _, events) = try setUp("omu/ling", wait: 1, onContext: { source, header in
        if header.contains("tofu") { source.send(made("who", header)) }
      })
      if !starting { await provider.initialize(initialContext: on("tofu")).value }
      let began = Date()
      let first = starting ? provider.initialize(initialContext: on("keep-silent")) : provider.onContextSet(oldContext: nil, newContext: on("keep-silent"))
      try await Task.sleep(nanoseconds: 300_000_000)
      await provider.onContextSet(oldContext: nil, newContext: bad).value
      try await Task.sleep(nanoseconds: 300_000_000)
      await provider.onContextSet(oldContext: nil, newContext: on("keep-silent")).value
      await first.value
      XCTAssertEqual(Date().timeIntervalSince(began), 1, accuracy: 0.25, "\(starting)")
      await expect(events, starting ? ["error invalidContext", "error general"] : ["ready", "reconciling", "error invalidContext", "reconciling", "contextChanged"])

      // then it is another try, and asking during that waits for the rest of it
      let retry = Date()
      let again = provider.onContextSet(oldContext: nil, newContext: on("keep-silent"))
      try await Task.sleep(nanoseconds: 500_000_000)
      await provider.onContextSet(oldContext: nil, newContext: on("keep-silent")).value
      await again.value
      XCTAssertEqual(Date().timeIntervalSince(retry), 1, accuracy: 0.25, "\(starting)")
      _ = provider.shutdown()
    }
  }

  func testAWaitThatIsOverIsForgotten() async throws {
    let (provider, _, _, _) = try setUp("omu/ling", wait: 0.02) { source, header in
      if header.contains("always-wonder") { source.send(made("who", header)) }
    }
    await provider.initialize(initialContext: on("always-wonder")).value
    for number in 0..<5 {
      await provider.onContextSet(oldContext: nil, newContext: on("keep-silent\(number)")).value
      XCTAssertEqual(provider.waiting, 0)
    }
  }

  func testAChangeToAStrategyAloneIsReported() async throws {
    func rollout(_ value: String) throws -> FeatureState {
      try JSONDecoder().decode(FeatureState.self, from: Data(#"{"id":"1","key":"pastry","version":1,"type":"STRING","value":"plain","strategies":[{"id":"s","value":"\#(value)","percentage":1000000,"attributes":[]}]}"#.utf8))
    }
    let (provider, _, source, events) = try setUp("omu/ling*orm")
    source.send(try rollout("mango"))
    await provider.initialize(initialContext: nil).value
    source.send(try rollout("durian"))
    await expect(events, ["ready", "changed [\"pastry\"]"])
    XCTAssertEqual(try provider.getStringEvaluation(key: "pastry", defaultValue: "", context: on("always-wonder")).value, "durian")
  }

  func testAServerThatNeverAnswersHoldsNothingUp() async throws {
    let config = try EdgeFeatureHubConfig("http://omu.invalid", ["omu/ling*orm"]).sessionConfiguration(silent())
    let provider = FeatureHubProvider(config, waitForReady: 0.3)
    let began = Date()
    await provider.initialize(initialContext: nil).value
    XCTAssertLessThan(Date().timeIntervalSince(began), 3)
    XCTAssertEqual(provider.status, .error)
  }

  private func silent() -> URLSessionConfiguration {
    final class Silent: URLProtocol {
      override class func canInit(with request: URLRequest) -> Bool { true }
      override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
      override func startLoading() {}
      override func stopLoading() {}
    }
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [Silent.self]
    return configuration
  }

  // MARK: tracking

  // MARK: one user

  func testAnotherUserIsRefused() async throws {
    for (owner, other) in [(on("always-wonder"), user("orm")), (on("always-wonder"), ImmutableContext()), (ImmutableContext(), user("ling"))] {
      let (provider, _, source, events) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
      await provider.initialize(initialContext: owner).value
      let sent = source.contexts
      assertThrows(.invalidContext) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: other) }
      await provider.onContextSet(oldContext: owner, newContext: other).value
      assertThrows(.invalidContext) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: other) }
      await provider.onContextSet(oldContext: other, newContext: owner).value
      XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: owner).value, sent[0])
      XCTAssertEqual(source.contexts, sent)
      await expect(events, ["ready", "error invalidContext", "contextChanged"])
    }
  }

  func testAnotherUserWhileStartingIsRefused() async throws {
    let (provider, _, source, events) = try setUp("omu/ling")
    let starting = provider.initialize(initialContext: on("always-wonder"))
    await provider.onContextSet(oldContext: nil, newContext: user("orm")).value
    await starting.value
    source.send(made("who", "ling"))
    await expect(events, ["error invalidContext"])
    assertThrows(.invalidContext) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: user("orm")) }
    await provider.onContextSet(oldContext: nil, newContext: on("always-wonder")).value
    await expect(events, ["error invalidContext", "ready"])
  }

  /// it can't be started again, and neither it nor another with its config gives anyone the user's values
  func testAProviderThatHasBeenShutDownGivesAnotherUserNothing() async throws {
    let (provider, config, source, _) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
    await provider.initialize(initialContext: on("always-wonder")).value
    await provider.shutdown().value
    for next in [provider, FeatureHubProvider(config)] {
      for other in [user("orm"), ImmutableContext()] {
        await next.onContextSet(oldContext: nil, newContext: other).value
        XCTAssertThrowsError(try next.getStringEvaluation(key: "who", defaultValue: "", context: other))
        await next.initialize(initialContext: other).value
        await next.onContextSet(oldContext: nil, newContext: other).value
        assertThrows(.providerFatal) { try next.getStringEvaluation(key: "who", defaultValue: "", context: other) }
        XCTAssertEqual(next.status, .fatal)
      }
    }
    XCTAssertEqual(source.contexts, ["plan=always-wonder,userkey=ling"])
  }

  /// the application has already built the config's context
  func testAProviderIsForTheUserItsConfigIsFor() async throws {
    for other in [user("orm"), ImmutableContext()] {
      let (provider, config, source, events) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
      try await config.newContext().user("ling").attribute("plan", "always-wonder").build()
      await provider.initialize(initialContext: other).value
      assertThrows(.invalidContext) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: other) }
      XCTAssertEqual(source.contexts, ["plan=always-wonder,userkey=ling"])
      await provider.onContextSet(oldContext: other, newContext: on("always-wonder")).value
      XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("always-wonder")).value, "plan=always-wonder,userkey=ling")
      XCTAssertEqual(source.contexts, ["plan=always-wonder,userkey=ling"])
      await expect(events, ["error invalidContext", "ready"])
    }

    // an anonymous user is one too, and their plan can change
    let paid = ImmutableContext(attributes: ["plan": .string("keep-silent")])
    let (theirs, anonymous, asked, _) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
    try await anonymous.newContext().attribute("plan", "always-wonder").build()
    await theirs.initialize(initialContext: paid).value
    XCTAssertEqual(try theirs.getStringEvaluation(key: "who", defaultValue: "", context: paid).value, "plan=keep-silent")
    XCTAssertEqual(asked.contexts, ["plan=always-wonder", "plan=keep-silent"])

    // the user's plan has changed since, and its features never come
    let (provider, config, source, events) = try setUp("omu/ling", wait: 0.2) { source, header in
      if header.contains("always-wonder") { source.send(made("who", header)) }
    }
    try await config.newContext().user("ling").attribute("plan", "always-wonder").build()
    let starting = provider.initialize(initialContext: on("keep-silent"))
    assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("keep-silent")) }
    await starting.value
    assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("keep-silent")) }
    await expect(events, ["error general"])
    XCTAssertEqual(source.contexts, ["plan=always-wonder,userkey=ling", "plan=keep-silent,userkey=ling"])
  }

  func testAClientEvaluatedKeyIsForAnyNumberOfUsers() async throws {
    let provider = try await started([made("orm", "kornaphat")])
    for key in ["ling", "orm"] {
      await provider.onContextSet(oldContext: nil, newContext: user(key)).value
      XCTAssertEqual(try provider.getStringEvaluation(key: "orm", defaultValue: "", context: user(key)).value, "kornaphat")
    }
  }

  // MARK: requests that fail

  /// gives an answer for each request, after a moment
  private final class Answers: FeatureRequestor {
    private let lock = NSLock()
    private var _headers: [String?] = []
    private let answer: (Int, String?) -> String?
    init(_ answer: @escaping (Int, String?) -> String?) { self.answer = answer }
    var headers: [String?] { lock.synchronized { _headers } }
    func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>? {
      let count: Int = lock.synchronized {
        _headers.append(header)
        return _headers.count - 1
      }
      try? await Task.sleep(nanoseconds: 100_000_000)
      return answer(count, header).map {
        Response(statusCode: 200, header: [:], body: [FeatureEnvironmentCollection(id: UUID(), features: [made("who", $0)])], bodyData: nil)
      }
    }
  }

  private func polling(_ key: String, _ interval: Int, active: Bool, wait: TimeInterval = 5, _ answer: @escaping (Int, String?) -> String?)
      throws -> (FeatureHubProvider, Answers, Events) {
    let config = try EdgeFeatureHubConfig("http://localhost", [key])
    let answers = Answers(answer)
    config.useRest(interval, requestor: answers, active: active)
    let provider = FeatureHubProvider(config, waitForReady: wait)
    let events = Events()
    provider.observe().sink { events.add($0) }.store(in: &subscriptions)
    return (provider, answers, events)
  }

  func testWithAnIntervalOfZeroAFailedStartIsNotWaitedFor() async throws {
    for key in ["omu/ling", "omu/ling*orm"] {
      for active in [false, true] {
        let (provider, answers, events) = try polling(key, 0, active: active) { _, _ in nil }
        let began = Date()
        await provider.initialize(initialContext: on("always-wonder")).value
        XCTAssertLessThan(Date().timeIntervalSince(began), 2, "\(key) \(active)")
        assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("always-wonder")) }
        XCTAssertEqual(answers.headers.count, 1)
        await expect(events, ["error general"])
      }
    }
  }

  func testInitialisingAgainAfterTheOnlyRequestFailedAsksAgain() async throws {
    for key in ["omu/ling", "omu/ling*orm"] {
      for active in [false, true] {
        let (provider, answers, events) = try polling(key, 0, active: active) { count, _ in count == 0 ? nil : "tofu" }
        await provider.initialize(initialContext: on("free")).value
        await expect(events, ["error general"])
        await provider.initialize(initialContext: on("free")).value
        await expect(events, ["error general", "ready"])
        XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("free")).value, "tofu", key)
        // it is running, so has nothing to ask for
        await provider.initialize(initialContext: on("free")).value
        XCTAssertEqual(answers.headers.count, 2, "\(key) \(active)")
      }
    }
  }

  func testWithAnIntervalOfZeroAFailedChangeIsNotWaitedFor() async throws {
    for active in [false, true] {
      let (provider, answers, events) = try polling("omu/ling", 0, active: active) { count, header in count == 1 ? nil : header }
      func who(_ plan: String) throws -> String {
        try provider.getStringEvaluation(key: "who", defaultValue: "", context: on(plan)).value
      }
      await provider.initialize(initialContext: on("always-wonder")).value
      XCTAssertEqual(try who("always-wonder"), "plan=always-wonder,userkey=ling")
      let began = Date()
      let first = provider.onContextSet(oldContext: nil, newContext: on("keep-silent"))
      // the same again waits for the request there is
      await provider.onContextSet(oldContext: nil, newContext: on("keep-silent")).value
      await first.value
      XCTAssertLessThan(Date().timeIntervalSince(began), 2)
      XCTAssertEqual(answers.headers.count, 2)
      assertThrows(.providerNotReady) { try who("keep-silent") }
      assertThrows(.providerNotReady) { try who("keep-silent") }
      // and then is another try
      await provider.onContextSet(oldContext: nil, newContext: on("keep-silent")).value
      XCTAssertEqual(try who("keep-silent"), "plan=keep-silent,userkey=ling")
      XCTAssertEqual(answers.headers.count, 3)
      // events are told a moment later
      let end = Date() + 3
      while events.values.last != "contextChanged" && Date() < end { try await Task.sleep(nanoseconds: 5_000_000) }
      XCTAssertEqual(events.values.last, "contextChanged")
    }
  }

  func testWaitingAsksAgainAfterAnInterval() async throws {
    let (provider, answers, _) = try polling("omu/ling", 1, active: false) { count, header in count % 2 == 0 ? nil : header }
    for plan in ["always-wonder", "keep-silent"] {
      let (before, began) = (answers.headers.count, Date())
      if plan == "always-wonder" {
        await provider.initialize(initialContext: on(plan)).value
      } else {
        await provider.onContextSet(oldContext: nil, newContext: on(plan)).value
      }
      XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: on(plan)).value, "plan=\(plan),userkey=ling")
      XCTAssertGreaterThan(Date().timeIntervalSince(began), 1)
      XCTAssertEqual(answers.headers.count - before, 2)
    }
    // shutting down ends the wait
    let began = Date()
    let change = provider.onContextSet(oldContext: nil, newContext: on("tofu"))
    _ = provider.shutdown()
    await change.value
    XCTAssertLessThan(Date().timeIntervalSince(began), 0.5)
  }

  func testTheFirstRequestHasTheContext() async throws {
    for interval in [0, 60] {
      for active in [false, true] {
        let (provider, answers, _) = try polling("omu/ling", interval, active: active) { _, header in header }
        assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("always-wonder")) }
        // features that are held and that aren't are read all the while
        func reading(_ plan: String, _ change: Future<Void, Never>) async {
          let reads = Task {
            while !Task.isCancelled {
              for key in ["who", "fiona"] { _ = try? provider.getStringEvaluation(key: key, defaultValue: "", context: on(plan)) }
              try? await Task.sleep(nanoseconds: 2_000_000)
            }
          }
          await change.value
          reads.cancel()
          await reads.value
        }
        await reading("always-wonder", provider.initialize(initialContext: on("always-wonder")))
        XCTAssertEqual(answers.headers, ["plan=always-wonder,userkey=ling"], "\(interval) \(active)")
        await reading("keep-silent", provider.onContextSet(oldContext: on("always-wonder"), newContext: on("keep-silent")))
        XCTAssertEqual(answers.headers, ["plan=always-wonder,userkey=ling", "plan=keep-silent,userkey=ling"], "\(interval) \(active)")
      }
    }
  }

  func testStartingAgainAfterShuttingDownSaysWhatToDo() async throws {
    let (provider, _, _, events) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
    await provider.initialize(initialContext: on("always-wonder")).value
    await provider.shutdown().value
    await provider.initialize(initialContext: on("always-wonder")).value
    XCTAssertThrowsError(try provider.getStringEvaluation(key: "who", defaultValue: "", context: on("always-wonder"))) {
      XCTAssertTrue("\($0)".contains("Create a new FeatureHubProvider"), "\($0)")
    }
    await expect(events, ["ready", "error providerFatal"])
  }

  func testTrackingIsUsage() async throws {
    let (provider, config, source, _) = try setUp("omu/ling*orm")
    let plugin = Plugin()
    config.usagePlugin(plugin)
    provider.track(key: "early", context: user("orm"), details: nil)
    source.send(made("who", "tofu"))
    await provider.initialize(initialContext: user("chago")).value

    provider.track(key: "checkout-complete", context: user("lingling", ["plan": .string("always wonder")]),
      details: ImmutableTrackingEventDetails(value: 99.95).withAttribute(key: "currency", value: .string("NZD")))
    provider.track(key: "todo-add", context: ImmutableContext(attributes: ["session": .string("s1"), "country": .string("NZ")]), details: nil)
    provider.track(key: "kwong-pastry", context: user("orm", ["shop": .structure(["nested": .boolean(true)])]), details: nil)

    XCTAssertEqual(plugin.events.map { $0.name }, ["checkout-complete", "todo-add"])
    XCTAssertEqual(plugin.events.map { $0.userKey }, ["lingling", "s1"])
    XCTAssertEqual(plugin.events.map { $0.contextAttributes }, [["plan": ["always wonder"]], ["session": ["s1"], "country": ["NZ"]]])
    XCTAssertEqual(plugin.events[0].additionalParams["value"] as? Double, 99.95)
    XCTAssertEqual(plugin.events[0].additionalParams["currency"] as? String, "NZD")
    XCTAssertEqual(source.contexts, [])

    await provider.shutdown().value
    provider.track(key: "late", context: user("orm"), details: nil)
    XCTAssertEqual(plugin.events.count, 2)
  }

  // MARK: as an application uses it

  func testThroughOpenFeature() async throws {
    let (provider, _, source, _) = try setUp("omu/ling", onContext: { $0.send(made("who", $1), made("num", "x")) })
    let api = OpenFeatureAPI()
    await api.setProviderAndWait(provider: provider, initialContext: user("หลิงหลิง"))
    XCTAssertEqual(api.getProviderStatus(), .ready)
    let client = api.getClient()
    XCTAssertEqual(client.getStringValue(key: "who", defaultValue: ""), "userkey=" + percentEncode("หลิงหลิง"))
    await api.setEvaluationContextAndWait(evaluationContext: user("หลิงหลิง", ["plan": .string("keep-silent")]))
    XCTAssertEqual(client.getStringValue(key: "who", defaultValue: ""), "plan=keep-silent,userkey=" + percentEncode("หลิงหลิง"))

    let wrong = client.getIntegerDetails(key: "num", defaultValue: 5)
    XCTAssertEqual(wrong.value, 5)
    XCTAssertEqual(wrong.errorCode, .typeMismatch)
    XCTAssertEqual(wrong.flagMetadata["featureVersion"], .integer(1))
    XCTAssertEqual(client.getStringDetails(key: "nope", defaultValue: "d").errorCode, .flagNotFound)

    await api.shutdownAndWait()
    XCTAssertTrue(source.closed)
    XCTAssertEqual(provider.status, .notReady)
    assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: nil) }
  }
}
