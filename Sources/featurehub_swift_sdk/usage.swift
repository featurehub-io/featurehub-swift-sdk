import Foundation

/// Something a user did, recorded so it can be looked at alongside the features they had
public struct UsageEvent {
  public let name: String
  /// the user, or their session if the context doesn't say who they are
  public let userKey: String?
  /// the rest of the context
  public let contextAttributes: [String: [String]]
  public let additionalParams: [String: Any]
}

/// Sends usage somewhere, such as an analytics tool. It isn't sent to FeatureHub.
public protocol UsagePlugin {
  func send(_ event: UsageEvent) throws
}

internal final class UsagePlugins {
  private let lock = NSLock()
  private var plugins: [UsagePlugin] = []

  func add(_ plugin: UsagePlugin) {
    lock.synchronized { plugins.append(plugin) }
  }

  func record(_ name: String, _ context: EvaluationAttributes, _ params: [String: Any]) {
    var attributes = context.text
    let user = attributes.removeValue(forKey: ContextKeys.userKey.rawValue)
    let userKey = (user ?? attributes[ContextKeys.session.rawValue])?.joined(separator: ",")
    let event = UsageEvent(name: name, userKey: userKey, contextAttributes: attributes, additionalParams: params)

    for plugin in lock.synchronized({ plugins }) {
      do {
        try plugin.send(event)
      } catch {
        logger.warning("a usage plugin failed to send \(name): \(kind(of: error))")
      }
    }
  }
}
