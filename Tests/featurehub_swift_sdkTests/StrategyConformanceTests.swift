import AnyCodable
import Foundation
import XCTest
@testable @_spi(FeatureHub) import featurehub_swift_sdk

/// Every SDK has to agree on what a rollout strategy matches, so these run the vectors shared by all of
/// them: Fixtures/typescript_golden.json is a copy of the one in featurehub-sdk-docs, and
/// spec_vectors.json the ones listed in rollout-strategies.yaml
final class StrategyConformanceTests: XCTestCase {
  private struct Fixture: Decodable {
    struct Murmur: Decodable { let key: String; let hash: UInt32 }
    struct Percentage: Decodable { let key: String; let id: String; let value: Int }
    struct Apply: Decodable {
      let name: String
      let strategies: [FeatureRolloutStrategy]
      let featureValueId: String
      let context: [String: AnyCodable]
      let matched: Bool
      let value: AnyCodable?
      let strategyId: String?
    }

    let murmur: [Murmur]
    let percentage: [Percentage]
    let matchers: [Vector]
    let apply: [Apply]
  }

  private struct Vector: Decodable {
    let type: RolloutStrategyFieldType
    let conditional: RolloutStrategyAttributeConditional
    let values: [AnyCodable]
    let supplied: AnyCodable
    let result: AnyCodable
  }

  private struct SpecVectors: Decodable {
    struct PercentageKey: Decodable {
      let percentageAttributes: [String]
      let context: [String: AnyCodable]
      let key: String
    }

    let matcher: [Vector]
    let utc: [Vector]
    let lists: [Vector]
    let unicode: [Vector]
    struct ContextSha: Decodable {
      let attributes: [String: [AnyCodable?]]
      let header: String?
      let contextSha: String
    }

    struct Regex: Decodable { let pattern: String; let supplied: String; let result: Bool }
    struct Dates: Decodable { let not_date_times: [String]; let date_times: [String] }

    let regex: [Regex]
    let dates: Dates
    let percentage_keys: [PercentageKey]
    let context_sha: [ContextSha]
  }

  private func load<T: Decodable>(_ name: String) throws -> T {
    let url = try XCTUnwrap(Bundle.module.url(forResource: name, withExtension: "json", subdirectory: "Fixtures"))
    return try JSONDecoder().decode(T.self, from: Data(contentsOf: url))
  }

  private func check(_ vectors: [Vector], file: StaticString = #filePath, line: UInt = #line) throws {
    XCTAssertFalse(vectors.isEmpty, file: file, line: line)
    var failures: [String] = []
    for vector in vectors {
      let strategy = FeatureRolloutStrategy(id: "ling", value: "orm", attributes: [
        FeatureRolloutStrategyAttribute(conditional: vector.conditional, fieldName: "kwong", values: vector.values, type: vector.type)
      ])
      let context = try EvaluationAttributes(["kwong": vector.supplied])
      let matched = RolloutStrategies.apply([strategy], featureId: "fv", context: context) != nil
      // "throw" is where the TypeScript SDK throws, which for us is not matching
      if matched != (vector.result.value as? Bool ?? false) {
        failures.append("\(vector.type) \(vector.conditional) \(vector.values) <- \(vector.supplied): expected \(vector.result)")
      }
    }
    XCTAssert(failures.isEmpty, "\(failures.count) of \(vectors.count) failed:\n\(failures.prefix(40).joined(separator: "\n"))", file: file, line: line)
  }

  func testGoldenHashes() throws {
    let fixture: Fixture = try load("typescript_golden")
    XCTAssertEqual(fixture.murmur.count, 15)
    XCTAssertEqual(fixture.percentage.count, 400)
    for v in fixture.murmur {
      XCTAssertEqual(murmur3(v.key), v.hash, v.key)
    }
    for v in fixture.percentage {
      XCTAssertEqual(rolloutPercentage(key: v.key, featureId: v.id), v.value, v.key)
    }
  }

  func testGoldenMatchers() throws {
    let fixture: Fixture = try load("typescript_golden")
    XCTAssertEqual(fixture.matchers.count, 9493)
    try check(fixture.matchers)
  }

  func testGoldenApply() throws {
    let fixture: Fixture = try load("typescript_golden")
    XCTAssertEqual(fixture.apply.count, 465)
    for v in fixture.apply {
      let applied = RolloutStrategies.apply(v.strategies, featureId: v.featureValueId, context: try EvaluationAttributes(v.context))
      if v.name == "empty strategy first" {
        // a known bug of the TypeScript SDK, the spec says the 100% strategy should match
        XCTAssertEqual(applied?.strategyId, v.context.isEmpty ? nil : "all")
        continue
      }
      XCTAssertEqual(applied != nil, v.matched, "\(v.name) \(v.context)")
      XCTAssertEqual(applied?.strategyId, v.strategyId, "\(v.name) \(v.context)")
      XCTAssertEqual(applied?.value.map { AnyCodable($0) }, v.matched ? v.value : nil, "\(v.name) \(v.context)")
    }
  }

  func testSpecVectors() throws {
    let vectors: SpecVectors = try load("spec_vectors")
    try check(vectors.matcher)
    try check(vectors.lists)
    try check(vectors.unicode)
    for v in vectors.percentage_keys {
      XCTAssertEqual(try EvaluationAttributes(v.context).percentageKey(v.percentageAttributes), v.key)
    }
  }

  func testRegexVectors() throws {
    let vectors: SpecVectors = try load("spec_vectors")
    XCTAssertEqual(vectors.regex.count, 49)
    for v in vectors.regex {
      XCTAssertEqual(JavaScriptRegex.search(v.pattern, in: v.supplied), v.result, v.pattern)
    }
  }

  /// what JavaScript answers, for the halves of an emoji and for the characters that are for private use
  func testHalvesOfCharactersInRanges() {
    let (pineapple, privateUse) = ("🍍", "\u{E03C}\u{E74D}")
    for (pattern, text, matches) in [
      ("^🍍$", pineapple, true), ("^🍍$", privateUse, false), (#"^\ud83c\udf4d$"#, pineapple, true), (#"^\ud83c\udf4d$"#, privateUse, false),
      (#"^[\u0080-\uffff]{2}$"#, pineapple, true), (#"^[\u0080-\uffff]{2}$"#, privateUse, true), (#"^[\ud800-\uffff]{2}$"#, pineapple, true),
      (#"^[\ud800-\uffff]{2}$"#, privateUse, true), (#"^[\t-\udbff]"#, pineapple, true), (#"^[\t-\udbff]{2}$"#, pineapple, false),
      (#"^[\ue000-\uf8ff]"#, pineapple, false), (#"^[\ue000-\uf8ff]{2}$"#, privateUse, true), (#"^[^\u0000-\uffff]"#, pineapple, false),
      (#"^[\ue000-\ud800]"#, privateUse, false), (#"^[\ud800-\udbff][\udc00-\udfff]$"#, pineapple, true), (#"^[\ud800-\udfff]"#, privateUse, false),
      (#"^[a-z\ud800-\uffff0-9]{4}$"#, "o🍍1", true), (#"^[ก-\uffff]+$"#, "หลิง🍍", true), (#"^[ก-\uffff]+$"#, "orm", false)
    ] {
      XCTAssertEqual(JavaScriptRegex.search(pattern, in: text), matches, "\(pattern) \(text)")
    }
  }

  /// used where there is no CryptoKit, which is what these come from
  func testPortableSHA256() {
    for (text, hash) in [("", "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"),
                         ("abc", "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"),
                         (String(repeating: "a", count: 1000), "41edece42d63e8d9bf515a9ba6932e1c20cbc9f5a5d134645adb5db1b9737ea3")] {
      XCTAssertEqual(PortableSHA256.hash(Array(text.utf8)).map { String(format: "%02x", $0) }.joined(), hash)
      XCTAssertEqual(sha256(text), hash)
    }
    for length in 54...66 { // where the padding needs another block
      let text = String(repeating: "ท", count: length / 3) + String(repeating: "x", count: length % 3)
      XCTAssertEqual(PortableSHA256.hash(Array(text.utf8)).map { String(format: "%02x", $0) }.joined(), sha256(text))
    }
  }

  func testNumbersFromFoundationKeepTheirType() {
    XCTAssertEqual([NSNumber(value: true), NSNumber(value: 1), NSNumber(value: 1.5), NSNumber(value: Int64.max)].map { AttributeValue(any: $0) },
      [.boolean(true), .integer(1), .number(1.5), .integer(.max)])
  }

  /// also checked with Node
  func testOtherRanges() {
    for (pattern, text, matches) in [("^[a-c-e]$", "-", true), ("^[a-c-e]$", "d", false), ("^[--0]$", ".", true), ("^[a-]$", "-", true),
                                     ("^[-a]$", "-", true), ("^[\\u0041-\\u0043-Z]$", "-", true), ("^[\\u0041-\\u0043]$", "B", true),
                                     ("^[a-\\d-z]$", "m", false), ("(?<!a)b", "ab", false), ("(?<shop>omu)", "omu", true), ("(?>a)", "a", false)] {
      XCTAssertEqual(JavaScriptRegex.search(pattern, in: text), matches, "\(pattern) \(text)")
    }
  }

  /// one that isn't real is dropped, rather than being taken as another date
  func testOnlyRealDatesAreDates() throws {
    let vectors: SpecVectors = try load("spec_vectors")
    for (texts, matches) in [(vectors.dates.not_date_times, nil), (vectors.dates.date_times, true)] as [([String], Bool?)] {
      for text in texts {
        for type in [RolloutStrategyFieldType.date, .datetime] {
          let attribute = FeatureRolloutStrategyAttribute(conditional: .notEquals, fieldName: "keep-silent", values: ["1999-01-01"], type: type)
          XCTAssertEqual(StrategyMatcher.match(.string(text), attribute), matches, text)
        }
      }
    }
  }

  /// FeatureHub may add one later, and the rest of the feature still has to work
  // the specification's mixed_regex_vectors, which are for the values in either order
  func testAnInvalidPatternAmongTheValues() throws {
    for (pattern, supplied, result) in [("a++", "orm", true), ("(", "orm", true), ("[z-a]", "ling", false)] {
      for values in [[pattern, "^orm$"], ["^orm$", pattern]] {
        let attribute = FeatureRolloutStrategyAttribute(conditional: .regex, fieldName: "who", values: values.map { AnyCodable($0) }, type: .string)
        XCTAssertEqual(StrategyMatcher.match(AttributeValue(any: supplied)!, attribute), result, "\(values) \(supplied)")
      }
    }
  }

  // the specification's mixed_ip_vectors, which are for the values in either order
  func testAnInvalidIpAddressAmongTheValues() throws {
    for (conditional, values, supplied, result) in [
      (RolloutStrategyAttributeConditional.equals, ["2001:db8::/32", "10.0.0.0/8"], "10.1.1.1", true),
      (.includes, ["10.0.0.0/33", "10.0.0.0/8"], "10.1.1.1", true),
      (.equals, ["2001:db8::/32", "10.0.0.0/8"], "8.8.8.8", false),
      (.notEquals, ["2001:db8::/32", "10.0.0.0/8"], "8.8.8.8", false),
      (.excludes, ["10.0.0.0/33", "10.0.0.0/8"], "8.8.8.8", false),
    ] {
      for values in [values, values.reversed()] {
        let attribute = FeatureRolloutStrategyAttribute(conditional: conditional, fieldName: "ip", values: values.map { AnyCodable($0) }, type: .ipAddress)
        XCTAssertEqual(StrategyMatcher.match(AttributeValue(any: supplied)!, attribute), result, "\(conditional) \(values) \(supplied)")
      }
    }
  }

  func testAnUnknownAttributeTypeNeverMatches() throws {
    for attribute in [#"{"conditional":"NOT_EQUALS","fieldName":"userkey","type":"PASTRY","values":["x"]}"#,
                      #"{"conditional":"BAKED","fieldName":"userkey","type":"STRING","values":["x"]}"#,
                      #"{"conditional":"NOT_EQUALS","fieldName":"userkey","values":["x"]}"#] {
      let json = #"{"id":"f","key":"k","version":1,"type":"STRING","value":"plain","strategies":[{"id":"new","value":"no","percentage":1000000,"attributes":[\#(attribute)]},{"id":"uni","value":"yes","attributes":[{"conditional":"EQUALS","fieldName":"userkey","type":"STRING","values":["ling"]}]}]}"#
      let received = try JSONDecoder().decode(FeatureState.self, from: Data(json.utf8))
      // and it isn't lost, or the strategy would match everyone if a store kept the feature
      let stored = try JSONDecoder().decode(FeatureState.self, from: JSONEncoder().encode(received))
      for state in [received, stored] {
        for (user, expected) in [("ling", "uni"), ("orm", nil)] as [(String, String?)] {
          XCTAssertEqual(RolloutStrategies.apply(try XCTUnwrap(state.strategies), featureId: "f",
            context: try EvaluationAttributes(["userkey": user]))?.strategyId, expected, attribute)
        }
      }
    }
  }

  /// caches in front of FeatureHub key on these, so every SDK has to make the same ones
  func testContextHeaders() throws {
    let vectors: SpecVectors = try load("spec_vectors")
    XCTAssertEqual(vectors.context_sha.count, 9)
    for v in vectors.context_sha {
      let header = try EvaluationAttributes(v.attributes.mapValues { $0.map { $0?.value } }).header
      XCTAssertEqual(header, v.header)
      XCTAssertEqual(EvaluationAttributes.contextSha(header), v.contextSha)
    }
  }

  func testAnyContextIsMappedToAttributes() throws {
    let context = try EvaluationAttributes(["targetingKey": "ling", "Country": "thailand", "roles": ["admin", nil, 3.0], "Shop": true,
      "gone": nil, "at": Date(timeIntervalSince1970: 1795229248.456)])
    XCTAssertEqual(context.text, ["userkey": ["ling"], "country": ["thailand"], "roles": ["admin", "3"], "Shop": ["true"], "at": ["2026-11-21T02:47:28Z"]])
    XCTAssertThrowsError(try EvaluationAttributes(["shop": ["nested": true]]))
    XCTAssertThrowsError(try EvaluationAttributes(["shops": [["nested": true]]]))
  }

  /// a date-time without an offset is UTC wherever the device is
  func testDatesAreUtcInAnotherTimeZone() throws {
    let original = NSTimeZone.default
    defer { NSTimeZone.default = original }
    NSTimeZone.default = try XCTUnwrap(TimeZone(identifier: "Asia/Bangkok"))

    let vectors: SpecVectors = try load("spec_vectors")
    try check(vectors.utc)
  }

  func testNativeDatesAreNormalisedToUtc() throws {
    let attribute = FeatureRolloutStrategyAttribute(conditional: .equals, fieldName: "keep-silent",
      values: ["2021-05-05T10:00:00Z"], type: .datetime)
    XCTAssertEqual(StrategyMatcher.match(.date(Date(timeIntervalSince1970: 1620208800.9)), attribute), true)
    XCTAssertEqual(AttributeValue.date(Date(timeIntervalSince1970: -1)).text, "1969-12-31T23:59:59Z")
  }

  func testNowIsUsedWhenADateIsNotSupplied() throws {
    func strategy(_ type: RolloutStrategyFieldType, _ conditional: RolloutStrategyAttributeConditional, _ value: String) -> FeatureRolloutStrategy {
      FeatureRolloutStrategy(id: "uni", value: true, attributes: [
        FeatureRolloutStrategyAttribute(conditional: conditional, fieldName: "now", values: [AnyCodable(value)], type: type)
      ])
    }
    let none = EvaluationAttributes()
    XCTAssertNotNil(RolloutStrategies.apply([strategy(.datetime, .greater, "2020-01-01T00:00:00Z")], featureId: "tofu", context: none))
    XCTAssertNil(RolloutStrategies.apply([strategy(.datetime, .less, "2020-01-01T00:00:00Z")], featureId: "tofu", context: none))
    XCTAssertNotNil(RolloutStrategies.apply([strategy(.date, .greater, "2020-01-01")], featureId: "tofu", context: none))
    XCTAssertNil(RolloutStrategies.apply([strategy(.string, .notEquals, "2020-01-01")], featureId: "tofu", context: none))
  }

  func testTextComparesByCodeUnit() throws {
    func match(_ conditional: RolloutStrategyAttributeConditional, _ value: String, _ supplied: String) -> Bool? {
      StrategyMatcher.match(.string(supplied), FeatureRolloutStrategyAttribute(conditional: conditional, fieldName: "name",
        values: [AnyCodable(value)], type: .string))
    }
    XCTAssertEqual(match(.equals, "หลิงหลิง ศิริลักษณ์ คองi", "หลิงหลิง ศิริลักษณ์ คองi"), true)
    XCTAssertEqual(match(.includes, "玲", "鄺玲玲"), true)
    // the same text to Swift, but not to any other SDK
    XCTAssertEqual(match(.equals, "caf\u{e9}", "cafe\u{301}"), false)
    XCTAssertEqual(match(.startsWith, "e", "e\u{301}"), true)
  }

  func testRegexesAreJavaScripts() {
    func found(_ pattern: String, _ text: String) -> Bool {
      JavaScriptRegex.search(pattern, in: text)
    }
    XCTAssertFalse(found(#"^\d$"#, "๑"))
    XCTAssertTrue(found(#"^[\d-]+$"#, "20-19"))
    XCTAssertFalse(found("^ling$", "ling\n"))
    XCTAssertTrue(found("[[]", "["))
    XCTAssertFalse(found("[a&&b]", "c"))
    XCTAssertTrue(found("[a&&b]", "&"))
    XCTAssertFalse(found("[]", "orm"))
    XCTAssertTrue(found("^o{,2}$", "o{,2}"))
    XCTAssertTrue(found(#"^o{2}r\}$"#, "oor}"))
    XCTAssertFalse(found("a++", "aaa"))
    XCTAssertTrue(found(#"a\++"#, "a++"))
    XCTAssertFalse(found("(", "("))
    XCTAssertFalse(found(#"\w"#, "ห"))
    XCTAssertTrue(found(#"(?<name>o)rm\k<name>"#, "ormo"))
  }

  func testNumbersAreWrittenAsJavaScriptWritesThem() {
    let expected: [(Double, String)] = [(3, "3"), (-0.0, "0"), (2.5, "2.5"), (0.1, "0.1"), (1e21, "1e+21"), (1e20, "100000000000000000000"),
      (1.5e-7, "1.5e-7"), (0.000001, "0.000001"), (-123.456, "-123.456"), (123456789012, "123456789012"), (.nan, "NaN"), (-.infinity, "-Infinity"),
      (0.30000000000000004, "0.30000000000000004"), (12345678901234567890, "12345678901234567000")]
    for (value, text) in expected {
      XCTAssertEqual(javaScriptString(value), text)
    }
  }

  /// also checked with Node
  func testLettersThatAreOnlySpecialInOtherEngines() {
    for (pattern, text, matches) in [(#"^\p{L}$"#, "p{L}", true), (#"^\p{L}$"#, "o", false), (#"^\P{L}$"#, "P{L}", true), (#"^[\p{L}]+$"#, "{Lp}", true),
                                     (#"^\k$"#, "k", true), (#"^\k<orm>$"#, "k<orm>", true), (#"^(?<orm>o)\k<orm>$"#, "oo", true)] {
      XCTAssertEqual(JavaScriptRegex.search(pattern, in: text), matches, "\(pattern) \(text)")
    }
  }

  /// these are in the specification too, and were checked with Node
  func testRegexesMatchCodeUnits() {
    for (pattern, text, matches) in [("^.$", "🍍", false), ("^..$", "🍍", true), ("^[🍍]$", "🍍", false), ("^[🍍]{2}$", "🍍", true), ("🍍", "a🍍b", true),
                                     ("^🍍$", "🍌", false), (#"^\uD83C\uDF4D$"#, "🍍", true), (#"\uD83C"#, "🍍", true), ("^🍍+$", "🍍🍍", false),
                                     ("^(🍍)+$", "🍍🍍", true), (#"^\S\S$"#, "🍍", true), (#"^\W\W$"#, "🍍", true), ("[🍌-🍍]", "a", false), ("^...$", "กขค", true)] {
      XCTAssertEqual(JavaScriptRegex.search(pattern, in: text), matches, "\(pattern) \(text)")
    }
  }

  func testSmallNumbersFromFoundationAreNotBooleans() {
    XCTAssertEqual([NSNumber(value: Int8(127)), NSNumber(value: Int8(-1)), NSNumber(value: Int8(1)), NSNumber(value: false)].map { AttributeValue(any: $0) },
      [.integer(127), .integer(-1), .integer(1), .boolean(false)])
  }

  /// they look the same, so Swift says they are equal, but they are hashed as they are written
  func testPercentageKeysAreComparedAsTheyAreHashed() throws {
    let (one, two) = ("caf\u{e9}", "cafe\u{301}")
    XCTAssertEqual(one, two)
    let context = try EvaluationAttributes(["first": one, "second": two])
    let id = "kwong-pastry"
    let (low, high) = (rolloutPercentage(key: one, featureId: id), rolloutPercentage(key: two, featureId: id))
    XCTAssertNotEqual(low, high)
    func strategy(_ name: String, _ percentage: Int) throws -> FeatureRolloutStrategy {
      try JSONDecoder().decode(FeatureRolloutStrategy.self, from: Data(#"{"id":"\#(name)","percentage":\#(percentage),"percentageAttributes":["\#(name)"],"value":"x"}"#.utf8))
    }
    // neither share is enough on its own, so nothing matches
    XCTAssertNil(RolloutStrategies.apply([try strategy("first", low - 1), try strategy("second", high - 1)], featureId: id, context: context))
    // and the second is enough for its own key
    XCTAssertEqual(RolloutStrategies.apply([try strategy("first", low - 1), try strategy("second", high)], featureId: id, context: context)?.strategyId, "second")
  }
}
