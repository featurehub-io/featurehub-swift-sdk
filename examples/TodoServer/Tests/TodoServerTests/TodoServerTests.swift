@testable import TodoServer
import Foundation
import VaporTesting
import Testing
@preconcurrency import featurehub_swift_sdk

@Suite("App Tests")
struct TodoServerTests {
    init() {
        // there is nothing there, so no features
        setenv("FEATUREHUB_EDGE_URL", "http://127.0.0.1:1", 1)
        setenv("FEATUREHUB_CLIENT_API_KEY", "123/abc*def", 1)
    }

    @Test("Test Hello World Route")
    func helloWorld() async throws {
        try await withApp(configure: configure) { app in
            try await app.testing().test(.GET, "hello", afterResponse: { res async in
                #expect(res.status == .ok)
                #expect(res.body.string == "Hello, world!")
            })
        }
    }

    @Test("Every request has a FeatureHub context")
    func featureHubContext() async throws {
        try await withApp(configure: { app in
            try await configure(app)
            app.get("context") { req async -> String in
                req.storage[ClientContextKey.self] == nil ? "missing" : "present"
            }
        }) { app in
            try await app.testing().test(.GET, "context", afterResponse: { res async in
                #expect(res.status == .ok)
                #expect(res.body.string == "present")
            })
        }
    }

    @Test("Todos are kept for each user")
    func todos() async throws {
        try await withApp(configure: configure) { app in
            let tester = try app.testing()
            for (user, title) in [("lingling", "buy"), ("orm", "tofu")] {
                try await tester.test(.POST, "todo/\(user)", beforeRequest: { req in
                    try req.content.encode(["id": "1", "title": title])
                }, afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let list = try res.content.decode([Todo].self)
                    #expect(list.map(\.title) == [title])
                    #expect(list.map(\.resolved) == [false])
                })
            }
            try await tester.test(.PUT, "todo/orm/1/resolve", afterResponse: { res async throws in
                #expect(try res.content.decode([Todo].self).map(\.resolved) == [true])
            })
            try await tester.test(.DELETE, "todo/lingling", afterResponse: { res async in
                #expect(res.status == .noContent)
            })
            try await tester.test(.GET, "todo/lingling", afterResponse: { res async throws in
                #expect(try res.content.decode([Todo].self).isEmpty)
            })
            try await tester.test(.GET, "todo/orm", afterResponse: { res async throws in
                #expect(try res.content.decode([Todo].self).map(\.title) == ["tofu"])
            })
            // there is no FeatureHub
            try await tester.test(.GET, "health/readiness", afterResponse: { res async in
                #expect(res.status == .serviceUnavailable)
            })
        }
    }

    @Test("Features change the titles", arguments: [
        ("buy", "buy durian"), ("pay", "pay -16746.43"), ("find", "find bar"), ("buy tofu", "buy tofu")
    ])
    func titles(title: String, expected: String) throws {
        let config = try EdgeFeatureHubConfig("http://127.0.0.1:1", ["123/abc*def"])
        let repository = config.repository
        let context = config.newContext()
        defer { config.close() }
        #expect(processTitle(title, context) == title)

        let json = #"""
        [{"id": "1", "key": "FEATURE_STRING", "version": 1, "type": "STRING", "value": "durian"},
         {"id": "2", "key": "FEATURE_NUMBER", "version": 1, "type": "NUMBER", "value": -16746.43},
         {"id": "3", "key": "FEATURE_JSON", "version": 1, "type": "JSON", "value": "{\"foo\":\"bar\"}"}]
        """#
        let store = Features(try JSONDecoder().decode([FeatureState].self, from: Data(json.utf8)))
        config.featureStore(store)
        #expect(repository.readiness == .ready)
        #expect(processTitle(title, context) == expected)
    }

    @Test("Intervals", arguments: [("0", 0), ("5s", 5), ("5000ms", 5), ("1.5m", 90), ("1h", 3600), ("30", nil), ("0s", 0), ("0.0001s", nil), ("5.0001s", nil), ("1.1m", 66), ("0.4ms", nil), ("5.5s", nil), ("-5s", nil), ("1m30s", nil)])
    func intervals(text: String, seconds: Int?) {
        #expect(parseInterval(text) == seconds)
    }
}

private final class Features: FeatureStore {
    private let features: [FeatureState]

    init(_ features: [FeatureState]) {
        self.features = features
    }

    func attach(_ target: FeatureStoreTarget) {
        target.receiver.receive(features: features, source: "test")
    }

    func close() {}
}
