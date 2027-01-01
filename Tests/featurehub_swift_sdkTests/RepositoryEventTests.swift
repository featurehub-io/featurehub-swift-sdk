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
    // listeners are told later, and only of what is still so, so each has to have been before the next change
    await waitUntil { seen.values.count == 1 }
    repo.updateFeatures([state("pastry", "mango")])
    await waitUntil { pastry.values.count == 1 }
    repo.updateFeatures([state("pastry", "mango")])
    repo.updateFeatures([state("pastry", "durian", version: 2)])
    await waitUntil { pastry.values.count == 2 }
    repo.updateFeatures([state("pastry", "mango", version: 1)]) // older
    repo.notify(status: .bye)
    repo.contextChanging()
    await waitUntil { seen.values.count == 3 }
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

  func testAListenerIsOnlyToldWhatIsStillTrue() async {
    let repo = Repository()
    repo.updateFeatures([state("pastry", "mango")])
    let seen = Recorder<Readiness>()
    // the user's plan changes as soon as the first listener hears that there are features
    let first = repo.addReadinessListener { if $0 == .ready { repo.contextChanging() } }
    repo.addReadinessListener(seen.add)
    await waitUntil { !seen.values.isEmpty }
    await pause(0.05)
    XCTAssertEqual(seen.values, [.stalled])

    // and again when they are told together. It was ready in between, which is over.
    repo.updateFeatures([state("pastry", "durian")])
    await waitUntil { seen.values.count == 2 }
    await pause(0.05)
    XCTAssertEqual(seen.values, [.stalled, .stalled])
    first.cancel()
    repo.updateFeatures([state("pastry", "mango")])
    await waitUntil { seen.values.count == 3 }
    XCTAssertEqual(seen.values, [.stalled, .stalled, .ready])
  }

  func testConnectionEventsAreToldOnceAndToLateListeners() async {
    let repo = Repository()
    let seen = Recorder<String>()
    repo.updateFeatures([])
    repo.addReadinessListener { seen.add("\($0)") }
    repo.addConnectionEventListener { seen.add("\($0) while \(repo.readiness)") }
    await waitUntil { seen.values == ["ready"] }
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
    repo.receive(features: [state("orm", "stored"), state("only-stored", "x")], source: "char-siu-store")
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

  func testFeatureHubsCopyIsUsedUnlessAStoresIsNewer() {
    func made(_ version: Int64, type: FeatureValueType = .string, locked: Bool = false, strategy: AnyCodable? = nil) -> FeatureState {
      FeatureState(featureId: "1", key: "orm", l: locked, version: version, type: type, value: "chago",
        strategies: strategy.map { [FeatureRolloutStrategy(id: "isaan", value: $0)] })
    }
    let stored = made(3, strategy: "tofu")
    for hub in [made(3, locked: true, strategy: "tofu"), made(3, type: .json, strategy: "tofu"), made(3, strategy: "juad"), made(3), made(4)] {
      let repo = Repository()
      repo.receive(features: [stored], source: "char-siu-store")
      repo.updateFeatures([hub])
      XCTAssertEqual(repo.state("orm"), hub)
    }
    let repo = Repository()
    repo.receive(features: [stored], source: "char-siu-store")
    repo.updateFeatures([made(2, locked: true)])
    XCTAssertEqual(repo.state("orm"), stored)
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
    repo.receive(features: [made("2", 1, "stored")], source: "char-siu-store")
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
    // nor does a store's full set, and the feature is in it so isn't removed
    for whole in [false, true] {
      let late = made("1", "pastry", "mango")
      whole ? repo.receive(features: [late], source: "omu-co-store") : repo.updateFeature(late)
      XCTAssertFalse(repo.feature("pastry").exists, "\(whole)")
      XCTAssertEqual(repo.feature("char-siu").string, "durian", "\(whole)")
    }
    // with the same key FeatureHub's full set is no different
    repo.updateFeatures([made("1", "char-siu", "mango")])
    XCTAssertEqual(repo.feature("char-siu").string, "durian")
    // but it says which key the feature has
    repo.updateFeatures([made("1", "pastry", "mango")])
    XCTAssertEqual(repo.feature("pastry").string, "mango")
    XCTAssertFalse(repo.feature("char-siu").exists)
  }

  /// what each key has, whatever order the set is in
  private func results(_ held: [FeatureState], _ set: [FeatureState], source: String, _ keys: [String]) -> Set<[String?]> {
    Set([set, set.reversed()].map { set in
      let repo = Repository()
      repo.receive(features: held, source: "omu-co-store")
      repo.receive(features: set, source: source)
      return keys.map { repo.feature($0).string }
    })
  }

  func testTheOrderOfASetMakesNoDifference() {
    let held = [made("1", "ling", "a", 3), made("2", "orm", "b", 3)]
    let keys = ["ling", "orm", "chago"]
    for source in [FeatureSource.featureHub, "omu-co-store"] {
      XCTAssertEqual(results(held, [made("1", "orm", "a", 3), made("2", "ling", "b", 3)], source: source, keys), [["b", "a", nil]], source)
      XCTAssertEqual(results(held, [made("1", "orm", "a", 3), made("2", "chago", "b", 3)], source: source, keys), [[nil, "a", "b"]], source)
      // one made again with a key that another gave up
      XCTAssertEqual(results(held, [made("1", "chago", "a", 3), made("3", "ling", "c", 1), made("2", "orm", "b", 3)], source: source, keys),
        [["c", "b", "a"]], source)
    }
    // FeatureHub's set says where each is now, but a store's may be from before
    let older = [made("1", "orm", "a2", 2), made("2", "ling", "b2", 2)]
    XCTAssertEqual(results(held, older, source: FeatureSource.featureHub, keys), [["b2", "a2", nil]])
    XCTAssertEqual(results(held, older, source: "omu-co-store", keys), [["a", "b", nil]])
    // the second keeps its key, so the first can only take it if it is newer
    XCTAssertEqual(results(held, [made("1", "orm", "a2", 3), made("2", "ling", "b2", 2)], source: "omu-co-store", keys), [[nil, "a2", nil]])
    XCTAssertEqual(results([held[0], made("2", "orm", "b", 5)], [made("1", "orm", "a2", 4), made("2", "chago", "b2", 4)], source: "omu-co-store", keys),
      [["a", "b", nil]])
  }

  func testAStoresOldCopyDoesntUndoARename() async {
    for whole in [true, false] {
      func store(_ repo: Repository, _ features: FeatureState...) {
        whole ? repo.receive(features: features, source: "omu-co-store") : features.forEach { repo.receive(feature: $0, source: "omu-co-store") }
      }
      let repo = Repository()
      store(repo, made("1", "pastry", "mango"))
      repo.updateFeatures([made("1", "char-siu", "durian")])
      XCTAssertEqual(repo.feature("char-siu").string, "durian")
      let changes = Recorder<Set<String>>()
      repo.addFeaturesChangedListener(changes.add)

      store(repo, made("1", "pastry", "mango"))
      XCTAssertEqual(repo.feature("char-siu").string, "durian", "\(whole)")
      XCTAssertFalse(repo.feature("pastry").exists, "\(whole)")
      store(repo, FeatureState(featureId: "1", key: "char-siu", version: 1, type: .number, value: 5))
      XCTAssertEqual(repo.feature("char-siu").string, "durian", "\(whole)")
      // a newer one is news
      store(repo, made("1", "juad", "tofu", 2))
      XCTAssertEqual(repo.feature("juad").string, "tofu", "\(whole)")
      XCTAssertFalse(repo.feature("char-siu").exists, "\(whole)")
      await waitUntil { !changes.values.isEmpty }
      XCTAssertEqual(changes.values, [["char-siu", "juad"]], "\(whole)")
    }
  }

  func testARenamedFeatureKeepsItsKeyFromOneTheStoreStillHas() {
    for held in [Int64(1), 2] { // the store's copy can be older too
      for version in [Int64(1), 5] {
        for reversed in [false, true] {
          let repo = Repository()
          repo.updateFeatures([made("1", "char-siu", "durian", held)])
          let set = [made("1", "pastry", "mango"), made("2", "char-siu", "tofu", version)]
          repo.receive(features: reversed ? set.reversed() : set, source: "omu-co-store")
          XCTAssertEqual(repo.feature("char-siu").string, "durian", "\(held) \(version) \(reversed)")
          XCTAssertFalse(repo.feature("pastry").exists, "\(held) \(version) \(reversed)")
        }
      }
    }
  }

  /// the first took the key the second gave up, and has changed since, which is all the store has heard
  func testAStoresOutOfDateCopyDoesntHideTheFeatureThatHasItsKey() {
    for held in [Int64(1), 3] {
      for reversed in [false, true] {
        let repo = Repository()
        repo.updateFeatures([made("1", "pastry", "mango"), made("2", "juad", "tofu", held)])
        let set = [made("1", "pastry", "durian", 2), made("2", "pastry", "old")]
        repo.receive(features: reversed ? set.reversed() : set, source: "omu-co-store")
        XCTAssertEqual(repo.feature("pastry").string, "durian", "\(held) \(reversed)")
        XCTAssertEqual(repo.feature("juad").string, "tofu", "\(held) \(reversed)")
      }
    }
  }

  /// every set a store could still have of the features FeatureHub has sent
  func testNoOlderSetFromAStoreChangesAnything() async {
    let keys = ["ling", "orm", "chago", "fiona"]
    let changes = Recorder<Set<String>>()
    var (tried, wrong) = (0, [String]())
    for versions in [[Int64(2), 2, 2], [1, 1, 1], [1, 2, 1]] {
      let held = (0..<3).map { made("\($0)", keys[$0], AnyCodable("hub \($0)"), versions[$0]) }
      // each one's possible copies
      let copies = held.map { one in
        keys.flatMap { key in
          key == one.key ? [one] : (1...one.version!).map { made(one.featureId, key, "old", $0) }
        }
      }
      for a in copies[0] { for b in copies[1] { for c in copies[2] {
        for set in [[a, b, c], [a, c, b], [b, a, c], [b, c, a], [c, a, b], [c, b, a]] {
          let repo = Repository()
          repo.updateFeatures(held)
          repo.addFeaturesChangedListener(changes.add)
          repo.receive(features: set, source: "omu-co-store")
          tried += 1
          let now = keys.map { repo.feature($0).string }
          if now != ["hub 0", "hub 1", "hub 2", nil] { wrong.append("\(set.map { "\($0.featureId) \($0.key) \($0.version!)" }) of \(versions): \(now)") }
        }
      } } }
    }
    XCTAssertGreaterThan(tried, 2000)
    XCTAssertEqual(wrong.count, 0, "of \(tried), \(wrong.prefix(3))")
    await pause(0.1)
    XCTAssertEqual(changes.values.count, 0)
  }

  /// a store is known by its name, and anything else is FeatureHub or stands for it
  func testASourceIsAStoreIfItsNameSaysSo() {
    for (name, store) in [("omu-co-store", true), ("local-yaml-store", true), ("omu-co", false), ("store", false), ("omu-store-co", false)] {
      let repo = Repository()
      repo.contextChanging()
      repo.receive(features: [made("1", "char-siu", "durian")], source: name)
      XCTAssertEqual(repo.onlyHasStoredFeatures, store, name)
      // it can say what FeatureHub's features are, which a store can't
      repo.updateFeatures([made("1", "char-siu", "durian")])
      repo.receive(features: [made("1", "pastry", "mango")], source: name)
      XCTAssertEqual(repo.feature("char-siu").string, store ? "durian" : nil, name)
      XCTAssertEqual(repo.feature("pastry").string, store ? nil : "mango", name)
    }
  }

  /// the first took the second's key, and the second another, or was deleted. The store has yet to hear.
  func testAStoresOldCopyUnderAKeyAnotherWasRenamedFrom() {
    // [what FeatureHub says], [what the store still has], and what the keys pastry, char-siu and juad then have
    let cases: [([FeatureState], [FeatureState], [String?])] = [
      ([made("1", "char-siu", "a"), made("2", "juad", "b")], [made("1", "pastry", "x"), made("2", "char-siu", "y")], [nil, "a", "b"]),
      ([made("1", "char-siu", "a"), made("2", "juad", "b")], [made("1", "char-siu", "a"), made("2", "pastry", "y")], [nil, "a", "b"]),
      ([made("1", "char-siu", "a", 2), made("2", "juad", "b", 2)], [made("1", "pastry", "x"), made("2", "char-siu", "y")], [nil, "a", "b"]),
      ([made("1", "char-siu", "a", 2), made("2", "juad", "b", 2)], [made("1", "juad", "x"), made("2", "pastry", "y")], [nil, "a", "b"]),
      ([made("1", "char-siu", "a"), made("2", "pastry", "b")], [made("1", "pastry", "x"), made("2", "char-siu", "y")], ["b", "a", nil]),
      ([made("1", "char-siu", "a", 2), made("2", "pastry", "b", 2)], [made("1", "pastry", "x"), made("2", "juad", "y")], ["b", "a", nil]),
      ([made("1", "char-siu", "a", 2)], [made("1", "pastry", "x"), made("2", "char-siu", "y")], [nil, "a", nil]),
    ]
    for (index, (hub, stored, wanted)) in cases.enumerated() {
      for set in [stored, stored.reversed()] {
        for before in [false, true] {
          for whole in [false, true] {
            let repo = Repository()
            if before { repo.receive(features: set, source: "omu-co-store") }
            repo.updateFeatures(hub)
            whole ? repo.receive(features: set, source: "omu-co-store") : set.forEach { repo.receive(feature: $0, source: "omu-co-store") }
            XCTAssertEqual(["pastry", "char-siu", "juad"].map { repo.feature($0).string }, wanted, "\(index) \(before) \(whole)")
          }
        }
      }
    }
  }

  // MARK: the user's context changing

  /// holding what the user had before their plan changed
  private func changed(_ held: FeatureState...) -> Repository {
    let repo = Repository()
    repo.contextChanging()
    repo.updateFeatures(held)
    repo.contextChanging()
    return repo
  }

  func testTheFirstSetForAContextReplacesEverything() {
    for source in [FeatureSource.featureHub, "omu-co-store"] {
      let repo = changed(made("1", "pastry", "mango", 5), made("2", "chago", "fiona", 5))
      repo.receive(features: [made("1", "pastry", "durian", 4)], source: source)
      XCTAssertEqual(repo.feature("pastry").string, "durian", source)
      XCTAssertFalse(repo.feature("chago").exists, source)
      XCTAssertEqual(repo.readiness, .ready, source)
      // only the first
      repo.receive(features: [made("1", "pastry", "tofu", 3)], source: source)
      XCTAssertEqual(repo.feature("pastry").string, "durian", source)
    }
    // what FeatureHub said of the context before says nothing about this one
    let repo = changed(made("1", "char-siu", "durian"))
    repo.receive(features: [made("1", "pastry", "mango")], source: "omu-co-store")
    XCTAssertEqual(repo.feature("pastry").string, "mango")
    XCTAssertFalse(repo.feature("char-siu").exists)
  }

  func testASingleUpdateBeforeTheContextsFeaturesChangesNothing() async {
    for source in [FeatureSource.featureHub, "omu-co-store"] {
      let repo = changed(made("1", "pastry", "mango"))
      let (changes, raw) = (Recorder<Set<String>>(), Recorder<RawFeatureUpdate>())
      repo.addFeaturesChangedListener(changes.add)
      repo.addRawFeatureUpdateListener(raw.add)
      repo.receive(feature: made("1", "pastry", "durian", 9), source: source)
      repo.receive(feature: made("2", "chago", "fiona"), source: source)
      repo.receive(deleted: made("1", "pastry", "mango"), source: source)
      await waitUntil { raw.values.count == 3 } // a store may want them
      XCTAssertEqual(repo.feature("pastry").string, "mango", source)
      XCTAssertFalse(repo.feature("chago").exists, source)
      XCTAssertEqual(repo.readiness, .stalled, source)
      XCTAssertEqual(changes.values, [], source)

      repo.updateFeatures([made("1", "pastry", "tofu")])
      repo.receive(feature: made("1", "pastry", "durian", 9), source: source)
      XCTAssertEqual(repo.feature("pastry").string, "durian", source)
    }
    let empty = changed()
    empty.updateFeature(made("1", "pastry", "mango"))
    XCTAssertFalse(empty.feature("pastry").exists)
    // before there have been any features there is nothing to mix it with
    let new = Repository()
    new.contextChanging()
    new.contextChanging()
    new.updateFeature(made("1", "pastry", "mango"))
    XCTAssertTrue(new.feature("pastry").exists)
  }

  func testAListenerThatChangesTheContextWaitsForItsOwnFeatures() async {
    for onReadiness in [true, false] {
      let repo = Repository()
      repo.contextChanging()
      let told = OneShot()
      let once = NSLock()
      var listeners: [FeatureHubListener] = []
      let change = {
        if once.try() {
          repo.contextChanging()
          told.fire()
        }
      }
      listeners.append(onReadiness ? repo.addReadinessListener { if $0 == .ready { change() } } : repo.feature("pastry").addListener { _ in change() })
      repo.updateFeatures([made("1", "pastry", "mango", 5), made("2", "chago", "fiona", 5)])
      await told.wait(5)
      XCTAssertEqual(repo.readiness, .stalled, "\(onReadiness)")
      XCTAssertFalse(repo.featuresAreForContext, "\(onReadiness)")
      repo.updateFeatures([made("1", "pastry", "durian")])
      XCTAssertEqual(repo.readiness, .ready, "\(onReadiness)")
      XCTAssertEqual(repo.feature("pastry").string, "durian", "\(onReadiness)")
      XCTAssertFalse(repo.feature("chago").exists, "\(onReadiness)")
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
