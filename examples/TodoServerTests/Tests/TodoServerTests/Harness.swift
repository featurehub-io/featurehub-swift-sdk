import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import featurehub_swift_sdk

struct Failure: Error, CustomStringConvertible {
    let description: String

    init(_ description: String) {
        self.description = description
    }
}

/// what a feature can be set to
enum FeatureValue: Equatable, Sendable {
    case flag(Bool), number(Double), string(String), json(String)
    case notSet

    var any: Any {
        switch self {
        case .flag(let v): return v
        case .number(let v): return v
        case .string(let v), .json(let v): return v
        case .notSet: return NSNull()
        }
    }

    func isHeld(by feature: RepositoryFeatureState) -> Bool {
        switch self {
        case .flag(let v): return feature.flag == v
        case .number(let v): return feature.number == v
        case .string(let v): return feature.string == v
        case .json(let v): return feature.json == v
        case .notSet: return !feature.hasValue
        }
    }
}

/// Changes features with this SDK's updater, watches for the changes with this SDK, and calls the todo server
/// (featurehub-sdk-docs specs/todo-server-tests.yaml harness)
final class Harness {
    private let server: String
    private let config: EdgeFeatureHubConfig
    private let context: ClientContext
    /// how long a change can take to get back to us
    private let changeTimeout: TimeInterval
    let updater: FeatureUpdater

    private static func variable(_ name: String) -> String? {
        ProcessInfo.processInfo.environment[name].flatMap { $0.isEmpty ? nil : $0 }
    }

    private init() throws {
        guard let server = Harness.variable("APP_SERVER_URL"), let edge = Harness.variable("FEATUREHUB_EDGE_URL"),
              let key = Harness.variable("FEATUREHUB_CLIENT_API_KEY") else {
            throw Failure("APP_SERVER_URL, FEATUREHUB_EDGE_URL and FEATUREHUB_CLIENT_API_KEY have to be set")
        }
        self.server = server
        updater = FeatureUpdater(edge, key, timeout: 10)
        config = try EdgeFeatureHubConfig(edge, [key])

        // the todo server is polling, so we do too
        if let text = Harness.variable("FEATUREHUB_CONNECT_INTERVAL") {
            guard let interval = parseInterval(text), interval > 0 else {
                throw Failure("FEATUREHUB_CONNECT_INTERVAL has to be a whole number of seconds, such as 5s, and not \(text)")
            }
            try config.activePolling(interval)
            changeTimeout = TimeInterval(interval) + 4
        } else {
            try config.streaming()
            changeTimeout = 7
        }
        context = config.newContext()
    }

    static var isConfigured: Bool {
        variable("APP_SERVER_URL") != nil
    }

    /// connects, once the todo server is ready, for as long as the scenario takes
    static func run(_ scenario: (Harness) async throws -> Void) async throws {
        let harness = try Harness()
        defer { harness.config.close() }

        try await harness.until(60, every: 1, "the todo server at \(harness.server) isn't ready") {
            (try? await harness.call("GET", "/health/readiness")) != nil
        }
        let readiness = await harness.config.waitForReadiness(timeoutInSeconds: 30)
        guard readiness == .ready else {
            throw Failure("there are no features, FeatureHub is \(readiness)")
        }
        try await scenario(harness)
    }

    private func until(_ timeout: TimeInterval, every wait: TimeInterval, _ failure: @autoclosure () -> String,
                       _ done: () async throws -> Bool) async throws {
        let end = Date() + timeout
        while try await !done() {
            if Date() > end {
                throw Failure("\(failure()) after \(timeout) seconds")
            }
            try await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000))
        }
    }

    // MARK: features

    /// unlocks the feature and sets its value, then waits for that to arrive
    func set(_ key: String, _ value: FeatureValue) async throws {
        let result = value == .notSet ? await updater.clearValue(key, lock: false) : await updater.setValue(key, value.any, lock: false)
        guard result.success else {
            throw Failure("couldn't set \(key) to \(value): \(result)")
        }
        try await change(key, value, locked: false)
    }

    /// locks the feature, which has this value, then waits for that to arrive
    func lock(_ key: String, _ value: FeatureValue) async throws {
        func send() async throws {
            let result = await updater.setLock(key, true)
            guard result.success else {
                throw Failure("couldn't lock \(key): \(result)")
            }
        }
        try await send()
        try await change(key, value, locked: true, again: send)
    }

    private func change(_ key: String, _ value: FeatureValue, locked: Bool, again: (() async throws -> Void)? = nil) async throws {
        var reads = 0
        try await until(changeTimeout, every: 0.25, "\(key) isn't \(value) and \(locked ? "locked" : "unlocked")") {
            if isHeld(key, value, locked: locked) {
                return true
            }
            // one of two changes at the same time can be lost
            reads += 1
            if reads % 8 == 0 {
                try await again?()
            }
            return false
        }
    }

    func isHeld(_ key: String, _ value: FeatureValue, locked: Bool) -> Bool {
        let feature = context.feature(key)
        return feature.exists && feature.locked == locked && value.isHeld(by: feature)
    }

    // MARK: the todo server

    private struct Todo: Codable {
        let id: String
        let title: String
        let resolved: Bool
    }

    @discardableResult
    private func call(_ method: String, _ path: String, _ body: Data? = nil) async throws -> Data {
        guard let url = URL(string: server + path) else {
            throw Failure("\(server) isn't a URL")
        }
        var request = URLRequest(url: url, timeoutInterval: 10)
        request.httpMethod = method
        request.httpBody = body
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            throw Failure("\(method) \(path) answered with \(status)")
        }
        return data
    }

    /// gives the user a list with only this todo
    func add(_ title: String, for user: String) async throws {
        try await call("DELETE", "/todo/\(user)")
        try await call("POST", "/todo/\(user)", JSONEncoder().encode(Todo(id: "1", title: title, resolved: false)))
    }

    /// the server may see a change later than we do
    func expect(_ title: String, for user: String) async throws {
        var titles: [String] = []
        try await until(max(20, changeTimeout), every: 1, "the list should have '\(title)', but has \(titles)") {
            titles = try JSONDecoder().decode([Todo].self, from: await call("GET", "/todo/\(user)")).map { $0.title }
            return titles.contains(title)
        }
    }
}

/// The same as the todo server's (examples/TodoServer/Sources/TodoServer/FeatureHub.swift): 0, or a number of ms, s, m
/// or h that comes to a whole number of seconds
func parseInterval(_ text: String) -> Int? {
    if text == "0" {
        return 0
    }
    for (unit, scale) in [("ms", 0.001), ("s", 1), ("m", 60), ("h", 3600)] where text.hasSuffix(unit) {
        let digits = text.dropLast(unit.count)
        guard let first = digits.first, first.isNumber, digits.allSatisfy({ $0.isNumber || $0 == "." }),
              let number = Double(digits) else {
            return nil
        }
        // 1.1 minutes isn't quite 66 seconds as a Double
        let seconds = number * scale
        let whole = seconds.rounded()
        return abs(seconds - whole) < 1e-9 * max(1, whole) && (whole > 0 || number == 0) ? Int(exactly: whole) : nil
    }
    return nil
}
