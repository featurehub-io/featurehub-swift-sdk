import AnyCodable
import Foundation
import XCTest
@testable @_spi(FeatureHub) import featurehub_swift_sdk

final class RepositoryEventTests: XCTestCase {
  private struct Overrides: FeatureValueInterceptor {
    let values: [String: Any?]
    func match(_ key: String) -> InterceptorValue? {
      values[key].map { InterceptorValue($0) }
    }
  }

  private func state(_ key: String, _ value: AnyCodable?, version: Int64 = 1, type: FeatureValueType = .string, locked: Bool? = nil) -> FeatureState {
    FeatureState(featureId: key, key: key, l: locked, version: version, type: type, value: value)
  }

  func testReadinessIsOnlyToldWhenItChanges() async {
    let repo = Repository()
    let seen = Recorder<Readiness>()
    let changed = Recorder<Set<String>>()
    repo.addReadinessListener(seen.add)
    repo.addFeaturesChangedListener(changed.add)
    let pastry = Recorder<String?>()
    let listener = repo.feature("pastry").addListener { pastry.add($0.string) }

    repo.notify(status: .bye)
    // listeners are told later, and read the value as it is then, so each has to have been before the next change
    repo.updateFeatures([state("pastry", "mango")])
    await waitUntil { pastry.values.count == 1 }
    repo.updateFeatures([state("pastry", "mango")])
    repo.updateFeatures([state("pastry", "durian", version: 2)])
    await waitUntil { pastry.values.count == 2 }
    repo.updateFeatures([state("pastry", "mango", version: 1)]) // older
    repo.notify(status: .bye)
    repo.contextChanging()
    repo.updateFeatures([])

    await waitUntil { seen.values.count == 4 && changed.values.count == 3 && pastry.values.count == 3 }
    XCTAssertEqual(seen.values, [.notReady, .ready, .stalled, .ready])
    XCTAssertEqual(changed.values, [["pastry"], ["pastry"], ["pastry"]])
    XCTAssertEqual(pastry.values, [.some("mango"), "durian", nil].map { $0 })

    listener.cancel()
    repo.updateFeatures([state("pastry", "mango")])
    await waitUntil { changed.values.count == 4 }
    XCTAssertEqual(pastry.values.count, 3)
  }

  func testConnectionEventsAreToldOnceAndToLateListeners() async {
    let repo = Repository()
    let seen = Recorder<String>()
    repo.updateFeatures([])
    repo.addReadinessListener { seen.add("\($0)") }
    repo.addConnectionEventListener { seen.add("\($0) while \(repo.readiness)") }
    repo.markEnvironmentStale()
    repo.markEnvironmentStale()
    repo.notify(status: .failure)
    repo.notify(status: .failure)
    await waitUntil { seen.values.count == 4 }
    XCTAssertEqual(seen.values, ["ready", "stalled", "environmentStale while stalled", "connectionFailed while stalled"])

    let late = Recorder<ConnectionEvent>()
    repo.addConnectionEventListener(late.add)
    await waitUntil { late.values == [.connectionFailed, .environmentStale] }

    // features still arrive, but nothing says they will be kept up to date
    repo.updateFeatures([state("orm", "x")])
    XCTAssertEqual(repo.feature("orm").string, "x")
    XCTAssertEqual(repo.readiness, .stalled)
  }

  func testFailedIsFinal() {
    let repo = Repository()
    repo.notify(status: .failure)
    repo.updateFeatures([state("orm", "x")])
    XCTAssertEqual(repo.readiness, .failed)
  }

  func testInterceptorsOverrideFeaturesThatExist() {
    let repo = Repository()
    repo.updateFeatures([state("flag", false, type: .boolean), state("num", 1, type: .number), state("str", "a"),
      state("locked", "ours", locked: true), state("none", "x")])
    repo.registerFeatureValueInterceptor(allowOverrideLock: false,
      interceptor: Overrides(values: ["flag": "TRUE", "num": "7", "str": 3, "locked": "theirs", "none": nil, "missing": "tofu"]))

    XCTAssertEqual(repo.feature("flag").flag, true)
    XCTAssertEqual(repo.feature("num").number, 7)
    XCTAssertEqual(repo.feature("str").string, "3")
    XCTAssertEqual(repo.feature("locked").string, "ours")
    XCTAssertFalse(repo.feature("none").hasValue)
    XCTAssertNil(repo.feature("missing").string)
    XCTAssertFalse(repo.feature("missing").exists)

    repo.registerFeatureValueInterceptor(allowOverrideLock: true, interceptor: Overrides(values: ["locked": "mine", "str": "second"]))
    XCTAssertEqual(repo.feature("locked").string, "mine")
    XCTAssertEqual(repo.feature("str").string, "3")
  }

  func testAFeatureWithoutALockOrValueExists() {
    let repo = Repository()
    repo.updateFeatures([state("orm", nil)])
    XCTAssertTrue(repo.feature("orm").exists)
    XCTAssertFalse(repo.feature("orm").hasValue)
  }

  /// the id is part of what a percentage rollout hashes, so it has to be exactly what FeatureHub has
  func testIdsAreKeptAsTheyAreWritten() throws {
    let uuid = "8c5d3253-4974-4455-a684-954ce6a6110d"
    func decoded(_ id: String) throws -> FeatureState {
      try JSONDecoder().decode(FeatureState.self, from: Data(#"{"id":"\#(id)","key":"k","version":1,"type":"STRING","v":"s1","fp":{"shop":"omu&co"}}"#.utf8))
    }
    XCTAssertEqual(try decoded(uuid).featureId, uuid)
    XCTAssertEqual(try decoded(uuid).id, UUID(uuidString: uuid))
    XCTAssertEqual(try decoded(uuid.uppercased()).featureId, uuid.uppercased())
    XCTAssertEqual(try decoded("51a62218").featureId, "51a62218")
    XCTAssertEqual(try decoded("51a62218").id, try decoded("51a62218").id)
    XCTAssertNotEqual(try decoded("51a62218").id, try decoded("f1").id)
    XCTAssertEqual(FeatureState(id: UUID(uuidString: uuid)!, key: "k").featureId, uuid)

    let state = try decoded("f1")
    XCTAssertEqual(state.fp, ["shop": "omu&co"])
    XCTAssertEqual(try JSONDecoder().decode(FeatureState.self, from: JSONEncoder().encode(state)), state)
  }

  func testAStoresFeatureIsReplacedByFeatureHubs() {
    let repo = Repository()
    repo.receive(features: [state("orm", "stored"), state("only-stored", "x")], source: "char-siu")
    XCTAssertEqual(repo.readiness, .ready)
    let held = repo.feature("orm")
    repo.updateFeatures([FeatureState(id: UUID(), key: "orm", version: 1, type: .string, value: "stored")])
    repo.updateFeatures([FeatureState(id: UUID(), key: "orm", version: 1, type: .string, value: "hub")])
    XCTAssertEqual(held.string, "hub")
    XCTAssertFalse(repo.feature("only-stored").exists)
  }

  func testALateDeleteLeavesTheFeatureMadeAgain() throws {
    func deleted(_ json: String) throws -> FeatureState {
      try JSONDecoder().decode(DeletedFeature.self, from: Data(json.utf8)).state
    }
    for (json, exists) in [(#"{"key":"ling-orm","id":"1"}"#, true), (#"{"key":"ling-orm","id":"2"}"#, false),
                           (#"{"key":"ling-orm"}"#, false), (#"{"key":"ling-orm","id":null}"#, false)] {
      let repo = Repository()
      repo.updateFeatures([FeatureState(featureId: "1", key: "ling-orm", version: 7, type: .string, value: "old")])
      repo.updateFeatures([FeatureState(featureId: "2", key: "ling-orm", version: 1, type: .string, value: "new")])
      repo.deleteFeature(try deleted(json))
      XCTAssertEqual(repo.feature("ling-orm").exists, exists, json)
    }
  }

  func testALockIsAChangeWithoutANewVersion() async {
    let repo = Repository()
    let changed = Recorder<Set<String>>()
    let locks = Recorder<Bool>()
    repo.updateFeatures([state("orm", "x"), state("ling", "x")])
    repo.addFeaturesChangedListener(changed.add)
    repo.feature("orm").addListener { locks.add($0.locked) }

    let locked = [state("orm", "x", locked: true), state("ling", "x", locked: false)]
    repo.updateFeatures(locked)
    XCTAssertTrue(repo.feature("orm").locked)
    await waitUntil { locks.values == [true] }
    repo.updateFeatures(locked)
    repo.updateFeature(state("orm", "x"))
    await waitUntil { changed.values == [["orm"], ["orm"]] && locks.values == [true, false] }
  }

  func testAFeatureMadeAgainReplacesTheOldOne() async {
    func made(_ id: String, _ version: Int64, _ value: AnyCodable) -> FeatureState {
      FeatureState(featureId: id, key: "ling-orm", version: version, type: .string, value: value)
    }
    let repo = Repository()
    repo.updateFeatures([made("1", 7, "old")])
    let told = Recorder<String?>()
    repo.feature("ling-orm").addListener { told.add($0.string) }

    // these could be out of date
    repo.updateFeature(made("2", 1, "late"))
    XCTAssertEqual(repo.feature("ling-orm").string, "old")
    repo.receive(features: [made("2", 1, "stored")], source: "char-siu")
    XCTAssertEqual(repo.feature("ling-orm").string, "old")
    repo.updateFeatures([made("1", 6, "older")])
    XCTAssertEqual(repo.feature("ling-orm").string, "old")

    repo.updateFeatures([made("2", 1, "new")])
    XCTAssertEqual(repo.feature("ling-orm").string, "new")
    // it is one change, not a removal and then an addition
    await waitUntil { !told.values.isEmpty }
    repo.updateFeatures([])
    await waitUntil { told.values.count >= 2 }
    XCTAssertEqual(told.values, ["new", nil])
  }

  /// two environments can each have a feature with the same key
  func testAKeyThatIsThereTwiceDoesntFlipOnEveryPoll() async {
    func made(_ id: String, _ version: Int64) -> FeatureState {
      FeatureState(featureId: id, key: "ling-orm", version: version, type: .string, value: AnyCodable("\(id) \(version)"))
    }
    for (set, expected) in [([made("1", 7), made("2", 1)], "1 7"), ([made("2", 1), made("1", 7)], "1 7"), ([made("1", 3), made("2", 3)], "2 3")] {
      let repo = Repository()
      let changes = Recorder<Set<String>>()
      repo.addFeaturesChangedListener(changes.add)
      for _ in 1...3 {
        repo.updateFeatures(set)
        XCTAssertEqual(repo.feature("ling-orm").string, expected)
      }
      // listeners are told in order, so once this has arrived so has everything before it
      repo.updateFeatures(set + [state("tofu", "last")])
      await waitUntil { changes.values.contains(["tofu"]) }
      XCTAssertEqual(changes.values, [["ling-orm"], ["tofu"]])
    }
  }

  private func made(_ id: String, _ key: String, _ value: AnyCodable, _ version: Int64 = 1) -> FeatureState {
    FeatureState(featureId: id, key: key, version: version, type: .string, value: value)
  }

  /// the first was removed before the second was made, so nothing connects them but the key
  func testALateDeleteLeavesTheFeatureMadeAfterItWasRemoved() {
    for removal in ["delete", "set"] {
      let repo = Repository()
      repo.updateFeatures([made("1", "ling-orm", "old")])
      if removal == "delete" { repo.deleteFeature(made("1", "ling-orm", "old")) } else { repo.updateFeatures([]) }
      XCTAssertFalse(repo.feature("ling-orm").exists)
      repo.updateFeature(made("2", "ling-orm", "new"))
      repo.deleteFeature(made("1", "ling-orm", "old"))
      XCTAssertEqual(repo.feature("ling-orm").string, "new", removal)
      repo.deleteFeature(made("2", "ling-orm", "new"))
      XCTAssertFalse(repo.feature("ling-orm").exists, removal)
    }
  }

  /// the application may already have the feature with the key that another is renamed to
  func testAFeatureAskedForBeforeAnotherIsRenamedToItsKey() async {
    for whole in [false, true] {
      let repo = Repository()
      func send(_ state: FeatureState) { whole ? repo.updateFeatures([state]) : repo.updateFeature(state) }
      let early = repo.feature("char-siu")
      let told = Recorder<String?>()
      early.addListener { told.add($0.string) }
      send(made("1", "pastry", "mango"))
      let original = repo.feature("pastry")

      send(made("1", "char-siu", "durian", 2))
      for feature in [early, original, repo.feature("char-siu")] {
        XCTAssertEqual(feature.string, "durian", "\(whole)")
        XCTAssertEqual(feature.key, "char-siu", "\(whole)")
      }
      await waitUntil { told.values == ["durian"] }
      send(made("1", "char-siu", "tofu", 3))
      XCTAssertEqual(early.string, "tofu")
      await waitUntil { told.values == ["durian", "tofu"] }
      repo.deleteFeature(made("1", "char-siu", "tofu"))
      XCTAssertFalse(early.exists)
      // and it is still the feature with that key
      send(made("2", "char-siu", "made again"))
      XCTAssertEqual([early, original].map { $0.string }, ["made again", "made again"])
    }
  }

  func testAFeatureRenamedToTheKeyOfOneThatIsGoneReplacesIt() {
    let repo = Repository()
    repo.updateFeatures([made("1", "pastry", "mango"), made("2", "char-siu", "gone")])
    let held = repo.feature("char-siu")
    repo.updateFeatures([made("1", "char-siu", "durian", 2)])
    XCTAssertEqual(repo.feature("char-siu").string, "durian")
    XCTAssertEqual(held.string, "durian")
    XCTAssertFalse(repo.feature("pastry").exists)
    XCTAssertEqual(repo.featureStates.count, 1)
  }

  /// on its own it may be late, so says nothing about a newer one that has the key
  func testAFeatureRenamedOnItsOwnToAKeyInUse() async {
    for (held, taken) in [(Int64(7), false), (2, true), (1, true)] {
      let repo = Repository()
      repo.updateFeatures([made("1", "pastry", "mango"), made("2", "char-siu", "pork", held)])
      let changed = Recorder<Set<String>>()
      repo.addFeaturesChangedListener(changed.add)
      let old = repo.feature("char-siu")
      let told = Recorder<String?>()
      old.addListener { told.add($0.string) }

      repo.updateFeature(made("1", "char-siu", "durian", 2))
      XCTAssertEqual(repo.feature("char-siu").string, taken ? "durian" : "pork", "\(held)")
      XCTAssertEqual(old.string, taken ? "durian" : "pork", "\(held)")
      XCTAssertEqual(repo.feature("pastry").string, taken ? nil : "mango", "\(held)")
      XCTAssertEqual(repo.featureStates.count, taken ? 1 : 2, "\(held)")
      // the one that had the key has gone, so deleting it changes nothing
      repo.deleteFeature(made("2", "char-siu", "pork", held))
      XCTAssertEqual(repo.feature("char-siu").string, taken ? "durian" : nil, "\(held)")
      let wanted: [Set<String>] = taken ? [["pastry", "char-siu"]] : [["char-siu"]]
      await waitUntil { changed.values == wanted && told.values == [taken ? "durian" : nil] }
    }
  }

  func testALateUpdateDoesntBringTheOldKeyBack() {
    let repo = Repository()
    repo.updateFeatures([made("1", "pastry", "mango")])
    repo.updateFeature(made("1", "char-siu", "durian", 2))
    // nor does a full set, and the feature is in it so isn't removed
    for whole in [false, true] {
      let late = made("1", "pastry", "mango")
      whole ? repo.updateFeatures([late]) : repo.updateFeature(late)
      XCTAssertFalse(repo.feature("pastry").exists, "\(whole)")
      XCTAssertEqual(repo.feature("char-siu").string, "durian", "\(whole)")
    }
  }

  func testAKeyAloneIsAChange() {
    for whole in [false, true] {
      let repo = Repository()
      repo.updateFeatures([made("1", "pastry", "mango")])
      let renamed = made("1", "char-siu", "mango")
      whole ? repo.updateFeatures([renamed]) : repo.updateFeature(renamed)
      XCTAssertEqual(repo.feature("char-siu").string, "mango")
      XCTAssertFalse(repo.feature("pastry").exists)
      repo.deleteFeature(made("1", "pastry", "mango"))
      XCTAssertFalse(repo.feature("char-siu").exists)
    }
  }

  func testFeaturesThatSwapKeys() {
    let repo = Repository()
    repo.updateFeatures([made("1", "ling", "a"), made("2", "orm", "b")])
    let (first, second) = (repo.feature("ling"), repo.feature("orm"))
    repo.updateFeatures([made("1", "orm", "a", 2), made("2", "ling", "b", 2)])
    XCTAssertEqual([repo.feature("ling").string, repo.feature("orm").string], ["b", "a"])
    XCTAssertEqual([first.string, second.string], ["a", "b"])
  }

  /// what decides a rollout can change without the version, the value or the lock
  func testAChangeToWhatDecidesARolloutIsAChange() async throws {
    func rollout(_ id: String, _ value: String) throws -> FeatureState {
      try JSONDecoder().decode(FeatureState.self, from: Data(#"{"id":"\#(id)","key":"pastry","version":1,"type":"STRING","value":"plain","strategies":[{"id":"s","value":"\#(value)","percentage":500000,"attributes":[]}]}"#.utf8))
    }
    let repo = Repository()
    repo.updateFeatures([try rollout("fv1", "mango")])
    let told = Recorder<String>()
    let changed = Recorder<Set<String>>()
    repo.feature("pastry").addListener { _ in told.add("told") }
    repo.addFeaturesChangedListener(changed.add)
    func value() -> Any? { repo.evaluate("pastry", repo.state("pastry"), try! EvaluationAttributes(["userkey": "user0"])).value }
    XCTAssertEqual(value() as? String, "mango")

    repo.updateFeatures([try rollout("fv1", "durian")])
    XCTAssertEqual(value() as? String, "durian")
    await waitUntil { told.values.count == 1 && changed.values.count == 1 }
    repo.updateFeatures([try rollout("fv1", "durian")])
    // the id is part of what the percentage is worked out from
    repo.updateFeatures([try rollout("fv2", "durian")])
    await waitUntil { told.values.count == 2 && changed.values.count == 2 }

    // as it is written: a percentage is worked out from the text
    let id = "b5e8a1de-3c7a-4c0e-9d57-0a4a5d3f2c11"
    repo.updateFeatures([try rollout(id, "durian")])
    repo.updateFeatures([try rollout(id.uppercased(), "durian")])
    XCTAssertEqual(repo.state("pastry")?.featureId, id.uppercased())
    await waitUntil { told.values.count == 4 && changed.values.count == 4 }
  }
}
