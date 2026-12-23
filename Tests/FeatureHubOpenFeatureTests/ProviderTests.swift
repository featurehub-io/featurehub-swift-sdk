import Combine
import Foundation
import OpenFeature
import XCTest
@testable import FeatureHubOpenFeature
@testable import featurehub_swift_sdk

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
    await provider.initialize(initialContext: user("ling")).value
    await provider.onContextSet(oldContext: nil, newContext: user("orm")).value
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

  /// a server that is unavailable for the first request
  private final class FirstUnavailable: URLProtocol {
    private static let lock = NSLock()
    private static var count = 0
    static var requests: Int { lock.synchronized { count } }
    static func reset() { lock.synchronized { count = 0 } }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}
    override func startLoading() {
      let first: Bool = FirstUnavailable.lock.synchronized {
        FirstUnavailable.count += 1
        return FirstUnavailable.count == 1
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
      DispatchQueue.global().asyncAfter(deadline: .now() + 0.2) { source.send(made("who", header, version: header.contains("orm") ? 2 : 1)) }
    })
    await provider.initialize(initialContext: user("ling")).value
    func who(_ key: String) throws -> [String?] {
      let result = try provider.getStringEvaluation(key: "who", defaultValue: "default", context: user(key))
      return [result.value, result.reason]
    }
    XCTAssertEqual(try who("ling"), ["userkey=ling", "STATIC"])
    // OpenFeature has the new context before we do
    XCTAssertEqual(try who("orm"), ["userkey=ling", "STALE"])

    let change = provider.onContextSet(oldContext: user("ling"), newContext: user("orm"))
    XCTAssertEqual(provider.status, .reconciling)
    XCTAssertEqual(try who("orm"), ["userkey=ling", "STALE"])
    assertThrows(.flagNotFound) { try provider.getStringEvaluation(key: "tofu", defaultValue: "", context: user("orm")) }
    await change.value
    XCTAssertEqual(try who("orm"), ["userkey=orm", "STATIC"])
    await provider.onContextSet(oldContext: nil, newContext: user("orm")).value
    // the features changed too, but that is what a context change is
    await expect(events, ["ready", "reconciling", "contextChanged"])
  }

  /// the config may already have the features of someone else
  func testAnotherContextsFeaturesAreNeverTheInitialOnes() async throws {
    for answer in ["features", "nothing", "failure"] {
      let (provider, config, source, _) = try setUp("omu/ling", wait: 0.3) { source, header in
        if header == "userkey=ling" {
          source.send(made("who", "ling"))
        } else {
          DispatchQueue.global().asyncAfter(deadline: .now() + 0.1) {
            if answer == "features" { source.send(made("who", "orm")) }
            if answer == "failure" { source.target.receiver.receiveFailure() }
          }
        }
      }
      let context = await config.newContext().user("ling").build()
      XCTAssertEqual(context.string("who"), "ling")

      let orm = user("orm")
      let initialised = provider.initialize(initialContext: orm)
      assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "-", context: orm) }
      await initialised.value
      XCTAssertEqual(source.contexts, ["userkey=ling", "userkey=orm"], answer)
      if answer == "features" {
        XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "-", context: orm).value, "orm")
      } else {
        assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "-", context: orm) }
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
      let (ling, orm) = (user("ling"), user("orm"))
      let first = provider.initialize(initialContext: ling)
      while source.contexts.isEmpty { await Task.yield() }
      let second = again == "set" ? provider.onContextSet(oldContext: ling, newContext: orm) : provider.initialize(initialContext: orm)

      // ling's features must never be given to orm
      var seen: Set<String> = []
      let end = Date() + 0.7
      while Date() < end {
        if let result = try? provider.getStringEvaluation(key: "who", defaultValue: "-", context: orm) {
          seen.insert("\(result.value) \(result.reason ?? "")")
        }
        try? await Task.sleep(nanoseconds: 2_000_000)
      }
      XCTAssertEqual(seen, ["userkey=orm STATIC"], again)
      await first.value
      await second.value
      XCTAssertEqual(provider.status, .ready, again)
      XCTAssertEqual(source.contexts.last, "userkey=orm", again)
      XCTAssertEqual(config.repository.readiness, .ready, again)
    }
  }

  func testReadingWhileTheContextChangesNeverGivesAnothersValue() async throws {
    let (provider, _, _, _) = try setUp("omu/ling") { source, header in source.send(made("who", header)) }
    let users = ["ling", "orm"]
    await provider.initialize(initialContext: user("ling")).value

    let end = Date() + 2
    let wrong = Recorded(), right = Recorded()
    let readers = (0..<8).map { number in
      Task.detached {
        let name = users[number % 2]
        let context = user(name)
        while Date() < end {
          for _ in 0..<100 {
            guard let result = try? provider.getStringEvaluation(key: "who", defaultValue: "-", context: context) else { continue }
            // one that says it is stale may be the previous context's
            if result.reason != "STALE" { (result.value == "userkey=\(name)" ? right : wrong).add() }
          }
          await Task.yield()
        }
      }
    }
    var changes = 0
    while Date() < end {
      changes += 1
      await provider.onContextSet(oldContext: user(users[(changes + 1) % 2]), newContext: user(users[changes % 2])).value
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
    source.onContext = { source, header in if header.contains("ling") { source.send(made("who", header)) } }
    await provider.initialize(initialContext: user("ling")).value

    await provider.onContextSet(oldContext: nil, newContext: user("orm")).value
    assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: user("orm")) }
    source.send(made("who", "late"))
    await expect(events, ["ready", "reconciling", "contextChanged", "changed [\"who\"]"])
    XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: user("orm")).value, "late")
  }

  func testOnceStoppedOnlyTheContextWithFeaturesHasAny() async throws {
    let (provider, _, source, events) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
    await provider.initialize(initialContext: user("ling")).value
    source.target.receiver.receiveFailure()
    await expect(events, ["ready", "stale"])
    XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: user("ling")).reason, "STATIC")

    source.onContext = nil
    await provider.onContextSet(oldContext: nil, newContext: user("orm")).value
    assertThrows(.providerNotReady) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: user("orm")) }
    XCTAssertEqual(provider.status, .stale)
    await provider.onContextSet(oldContext: nil, newContext: user("ling")).value
    XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: user("ling")).value, "userkey=ling")
  }

  func testAStoresFeaturesAreForTheFirstContext() async throws {
    let (provider, _, source, events) = try setUp("omu/ling", wait: 0.3)
    source.target.receiver.receive(features: [made("who", "stored")], source: "char-siu")
    await provider.initialize(initialContext: user("ling")).value
    XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: user("ling")).value, "stored")
    await expect(events, ["ready"])
  }

  func testAContextThatCantBeSentIsAnError() async throws {
    let bad = user("orm", ["shop": .structure([:])])
    let (provider, _, source, events) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
    await provider.initialize(initialContext: user("ling")).value
    await provider.onContextSet(oldContext: nil, newContext: bad).value
    assertThrows(.invalidContext) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: bad) }
    await provider.onContextSet(oldContext: nil, newContext: user("ling")).value
    await expect(events, ["ready", "error invalidContext", "contextChanged"])
    XCTAssertEqual(source.contexts, ["userkey=ling"])
  }

  private let bad = user("orm", ["shop": .structure([:])])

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
      await provider.onContextSet(oldContext: bad, newContext: user("orm")).value
      switch answer {
      case "features":
        await expect(events, ["error invalidContext", "ready"])
        XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: user("orm")).value, "userkey=orm")
      case "failure":
        await expect(events, ["error invalidContext", "error providerFatal"])
        assertThrows(.providerFatal) { try provider.getStringEvaluation(key: "who", defaultValue: "", context: user("orm")) }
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
        if header.contains("chago") { source.send(made("who", header)) }
      }
      if !starting { await provider.initialize(initialContext: user("chago")).value }
      let pending = starting ? provider.initialize(initialContext: user("ling")) : provider.onContextSet(oldContext: nil, newContext: user("ling"))
      let before = starting ? [] : ["ready", "reconciling"]
      await expect(events, before)
      await provider.onContextSet(oldContext: nil, newContext: bad).value
      source.send(made("who", "ling"))
      await pending.value
      try await Task.sleep(nanoseconds: 400_000_000) // longer than it waits
      await expect(events, before + ["error invalidContext"])
      XCTAssertEqual(provider.status, .error)

      // its features are here if it is given it again
      await provider.onContextSet(oldContext: nil, newContext: user("ling")).value
      XCTAssertEqual(try provider.getStringEvaluation(key: "who", defaultValue: "", context: user("ling")).reason, "STATIC")
      await expect(events, before + ["error invalidContext", starting ? "ready" : "contextChanged"])
    }
  }

  func testWhatHappenedWhileTheContextWasBadIsToldAfterIt() async throws {
    let (provider, _, source, events) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
    await provider.initialize(initialContext: user("ling")).value
    await provider.onContextSet(oldContext: nil, newContext: bad).value
    source.send(made("who", "changed", version: 2))
    source.target.receiver.markEnvironmentStale()
    await expect(events, ["ready", "error invalidContext"])
    await provider.onContextSet(oldContext: nil, newContext: user("ling")).value
    await expect(events, ["ready", "error invalidContext", "contextChanged", "changed [\"who\"]", "stale"])
    XCTAssertEqual(provider.status, .stale)
  }

  func testAskingAgainForTheSameContextDoesntWaitAnyLonger() async throws {
    let (provider, _, source, events) = try setUp("omu/ling", wait: 1, onContext: { source, header in
      if header.contains("ling") { source.send(made("who", header)) }
    })
    await provider.initialize(initialContext: user("ling")).value
    let began = Date()
    let first = provider.onContextSet(oldContext: nil, newContext: user("orm"))
    try await Task.sleep(nanoseconds: 600_000_000)
    let second = provider.onContextSet(oldContext: nil, newContext: user("orm"))
    await first.value
    await second.value
    XCTAssertEqual(Date().timeIntervalSince(began), 1, accuracy: 0.3)
    await expect(events, ["ready", "reconciling", "reconciling", "contextChanged"])

    // once it has given up, asking again is another try
    let retry = Date()
    await provider.onContextSet(oldContext: nil, newContext: user("orm")).value
    XCTAssertEqual(Date().timeIntervalSince(retry), 1, accuracy: 0.3)
    source.send(made("who", "orm"))
  }

  func testAWaitThatIsOverIsForgotten() async throws {
    let (provider, _, _, _) = try setUp("omu/ling", wait: 0.02) { source, header in
      if header.contains("ling") { source.send(made("who", header)) }
    }
    await provider.initialize(initialContext: user("ling")).value
    for number in 0..<5 {
      await provider.onContextSet(oldContext: nil, newContext: user("orm\(number)")).value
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
    XCTAssertEqual(try provider.getStringEvaluation(key: "pastry", defaultValue: "", context: user("ling")).value, "durian")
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

  func testTrackingIsUsage() async throws {
    let (provider, config, source, _) = try setUp("omu/ling", onContext: { $0.send(made("who", $1)) })
    let plugin = Plugin()
    config.usagePlugin(plugin)
    provider.track(key: "early", context: user("orm"), details: nil)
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
    // whose features we have is none of its business
    XCTAssertEqual(source.contexts, ["userkey=chago"])
    XCTAssertEqual(config.newContext().attr("userkey"), ["chago"])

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
    await api.setEvaluationContextAndWait(evaluationContext: user("orm"))
    XCTAssertEqual(client.getStringValue(key: "who", defaultValue: ""), "userkey=orm")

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
