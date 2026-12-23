import Vapor
// the SDK predates strict concurrency checking, but its contexts and config are safe to share
@preconcurrency import featurehub_swift_sdk

/// where the FeatureHub context for a request is kept in `Request.storage`
struct ClientContextKey: StorageKey {
    typealias Value = any ClientContext
}

extension Request {
    /// the FeatureHub context for this request, put there by `FeatureHubContextMiddleware`
    var featureHub: any ClientContext {
        guard let context = storage[ClientContextKey.self] else {
            fatalError("FeatureHubContextMiddleware has not been installed")
        }

        return context
    }
}

/// gives every incoming request a FeatureHub context
struct FeatureHubContextMiddleware: AsyncMiddleware {
    let config: any FeatureHubConfig

    func respond(to request: Request, chainingTo next: any AsyncResponder) async throws -> Vapor.Response {
        request.storage[ClientContextKey.self] = config.newContext()
        return try await next.respond(to: request)
    }
}

/// stops getting features when the server stops
struct CloseFeatureHub: LifecycleHandler {
    let config: EdgeFeatureHubConfig

    func shutdownAsync(_ application: Application) async {
        config.close()
    }
}

/// Chooses how the server gets its features, which it streams unless it is told otherwise.
/// - Parameters:
///   - type: streaming, active or passive
///   - interval: how often to poll, such as 30s. If there is only this then polling is active.
func connect(_ config: EdgeFeatureHubConfig, type: String?, interval: String?) throws {
    func seconds() throws -> Int {
        guard let interval, let seconds = parseInterval(interval) else {
            throw InvalidEnvironmentVariable(name: "FEATUREHUB_CONNECT_INTERVAL", expected: "a time such as 30s")
        }
        return seconds
    }

    switch type?.lowercased() ?? (interval == nil ? "streaming" : "active") {
    case "streaming": try config.streaming()
    case "active": try config.activePolling(seconds())
    case "passive": try config.passivePolling(seconds())
    default: throw InvalidEnvironmentVariable(name: "FEATUREHUB_CONNECT_TYPE", expected: "streaming, active or passive")
    }
}

/// 0, or a number of ms, s, m or h that comes to a whole number of seconds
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

struct InvalidEnvironmentVariable: Error, CustomStringConvertible {
    let name: String
    let expected: String

    var description: String {
        "the environment variable \(name) must be \(expected)"
    }
}

struct MissingEnvironmentVariable: Error, CustomStringConvertible {
    let name: String

    var description: String {
        "the environment variable \(name) must be set"
    }
}
