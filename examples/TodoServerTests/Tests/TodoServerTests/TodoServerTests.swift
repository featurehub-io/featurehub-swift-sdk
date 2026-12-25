import Testing
import featurehub_swift_sdk

private let upper = "FEATURE_TITLE_TO_UPPERCASE"
private let string = "FEATURE_STRING"
private let number = "FEATURE_NUMBER"
private let json = "FEATURE_JSON"

struct Scenario: Sendable, CustomTestStringConvertible {
    let id: String
    let key: String
    let value: FeatureValue
    var add = ""
    var expect = ""
    var other = FeatureValue.notSet

    var testDescription: String { id }
}

// The scenarios are in featurehub-sdk-docs specs/todo-server-tests.yaml. They all change the same features, so they
// are run one at a time.
//
// These use Swift Testing as XCTest's async tests sometimes never finish on Linux, even if there is nothing in them.
@Suite(.serialized, .enabled(if: Harness.isConfigured, "APP_SERVER_URL isn't set"))
struct TodoServerTests {
    /// the server under test (tag todo-api)
    @Suite(.serialized)
    struct TodoApiTests {
        @Test("todo-api", .timeLimit(.minutes(2)), arguments: [
            Scenario(id: "boolean-on", key: upper, value: .flag(true), add: "Buy eggs", expect: "BUY EGGS"),
            Scenario(id: "boolean-off", key: upper, value: .flag(false), add: "Buy eggs", expect: "Buy eggs"),
            Scenario(id: "string-milk", key: string, value: .string("milk"), add: "buy", expect: "buy milk"),
            Scenario(id: "string-bread", key: string, value: .string("bread"), add: "buy", expect: "buy bread"),
            Scenario(id: "string-multiple-words", key: string, value: .string("foo bar baz"), add: "buy", expect: "buy foo bar baz"),
            Scenario(id: "string-empty", key: string, value: .string(""), add: "buy", expect: "buy "),
            Scenario(id: "string-not-set", key: string, value: .notSet, add: "buy", expect: "buy"),
            Scenario(id: "number-one", key: number, value: .number(1), add: "pay", expect: "pay 1"),
            Scenario(id: "number-decimal", key: number, value: .number(507598.258978), add: "pay", expect: "pay 507598.258978"),
            Scenario(id: "number-zero", key: number, value: .number(0), add: "pay", expect: "pay 0"),
            Scenario(id: "number-negative", key: number, value: .number(-16746.43), add: "pay", expect: "pay -16746.43"),
            Scenario(id: "number-not-set", key: number, value: .notSet, add: "pay", expect: "pay"),
            Scenario(id: "json-bar", key: json, value: .json(#"{"foo":"bar"}"#), add: "find", expect: "find bar"),
            Scenario(id: "json-baz", key: json, value: .json(#"{"foo":"baz"}"#), add: "find", expect: "find baz"),
            Scenario(id: "json-not-set", key: json, value: .notSet, add: "find", expect: "find"),
        ])
        func todoApi(_ scenario: Scenario) async throws {
            try await Harness.run { harness in
                try await harness.set(upper, .flag(false))
                try await harness.set(scenario.key, scenario.value)
                try await harness.add(scenario.add, for: "lingling")
                try await harness.expect(scenario.expect, for: "lingling")
                try await harness.set(upper, .flag(false))
            }
        }
    }

    /// FeatureHub, and this SDK's updater and client (tag featurehub-only)
    @Suite(.serialized)
    struct FeatureHubOnlyTests {
        @Test("a locked feature can't be changed", .timeLimit(.minutes(2)), arguments: [
            Scenario(id: "boolean-lock", key: upper, value: .flag(true), other: .flag(false)),
            Scenario(id: "number-lock", key: number, value: .number(26), other: .number(35)),
            Scenario(id: "string-lock", key: string, value: .string("ugg-boots"), other: .string("run")),
        ])
        func locked(_ scenario: Scenario) async throws {
            try await Harness.run { harness in
                try await harness.set(scenario.key, scenario.value)
                try await harness.lock(scenario.key, scenario.value)
                let result = await harness.updater.setValue(scenario.key, scenario.other.any)
                #expect(result.outcome == .notPossible)
                #expect(harness.isHeld(scenario.key, scenario.value, locked: true))
                // which unlocks it
                try await harness.set(scenario.key, scenario.key == upper ? .flag(false) : scenario.value)
            }
        }

        @Test("a value of the wrong type is rejected", .timeLimit(.minutes(2)), arguments: [
            Scenario(id: "boolean-rejects-string", key: upper, value: .string("foo")),
            Scenario(id: "number-rejects-string", key: number, value: .string("foo")),
            Scenario(id: "json-rejects-non-json", key: json, value: .string("foo")),
        ])
        func rejected(_ scenario: Scenario) async throws {
            try await Harness.run { harness in
                let result = await harness.updater.setValue(scenario.key, scenario.value.any, lock: false)
                #expect(result.outcome == .invalid)
            }
        }
    }
}
