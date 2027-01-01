import Foundation

/// What a feature store is attached to
public struct FeatureStoreTarget {
  /// for the features the store holds
  public let receiver: FeatureReceiver
  /// for following the features as they change
  public let repository: FeatureRepository
  /// nil without a FeatureHub connection
  public let host: String?
  /// nil without a FeatureHub connection
  public let apiKey: String?
  /// your own server, if that is where the features are from
  public let featuresUrl: String?

  /// true if the features are for one context, which is sent to get them. A store that keeps features has to
  /// keep each context's apart, as it can outlast this config and the one user it is for.
  public let sendsContext: Bool
  private let currentHeader: () -> String?

  /// the current context as it is sent, nil if it isn't or has no attributes. This changes when the context
  /// does.
  public var contextHeader: String? {
    sendsContext ? currentHeader() : nil
  }

  internal init(receiver: FeatureReceiver, repository: FeatureRepository, host: String?, apiKey: String?, featuresUrl: String?,
                sendsContext: Bool, currentHeader: @escaping () -> String?) {
    self.receiver = receiver
    self.repository = repository
    self.host = host
    self.apiKey = apiKey
    self.featuresUrl = featuresUrl
    self.sendsContext = sendsContext
    self.currentHeader = currentHeader
  }

  private static let noEnvironment = "3ea0f571-c153-48bf-9543-df76c6f9ca50"

  public var connectsToFeatureHub: Bool {
    host != nil && apiKey != nil
  }

  /// true if the features' strategies are evaluated in the SDK, so the features are the same for everyone
  public var clientEvaluated: Bool {
    !sendsContext
  }

  /// the environment the API key is for. Without a key it is the same for everyone.
  public var environmentId: String {
    let parts = (apiKey ?? "").split(separator: "/", omittingEmptySubsequences: false).map(String.init)
    switch parts.count {
    case 2: return parts[0]
    case 3...: return parts[1]
    default: return FeatureStoreTarget.noEnvironment
    }
  }

  /// where the features are from, which is different for each environment and key
  public var featureUrl: String? {
    guard let host = host, let apiKey = apiKey else {
      return featuresUrl
    }
    return "\(host.hasSuffix("/") ? String(host.dropLast()) : host)/features/\(apiKey)"
  }
}

/// Keeps features somewhere else, so they are there before FeatureHub has answered or when it can't be
/// reached.
public protocol FeatureStore: AnyObject {
  /// Gives the receiver any features the store holds, using a source of its own whose name has to end in `-store`
  /// (`my-cache-store`, say) or they are taken to be FeatureHub's, and if it keeps a copy,
  /// follows the repository's raw updates. It must ignore updates from its own source.
  func attach(_ target: FeatureStoreTarget) throws
  /// stop following updates
  func close()
}
