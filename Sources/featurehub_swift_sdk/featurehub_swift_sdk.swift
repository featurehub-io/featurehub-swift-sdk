
import Foundation

public protocol EdgeService {
  func poll() async -> Void
  func context_change(_ new_header: String) async -> Void
  func close() -> Void
}


/// - notReady: there are no features yet
/// - ready: there are features, and they are up to date
/// - stalled: there are features and they can be used, but they may not be up to date: either the
///   context is changing, or the connection has stopped for good (see `ConnectionEvent`)
/// - failed: the connection was rejected before there were any features, and won't be tried again
public enum Readiness {
  case ready, notReady, stalled, failed
}

public protocol FeatureRepository {
  func feature(_ key: String) -> RepositoryFeatureState
  var readiness: Readiness { get }
  func registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)

  /// the connection updating the features was rejected, or gave up, and there will be no more updates
  var connectionFailed: Bool { get }
  /// FeatureHub says the environment is stale, and there will be no more updates
  var environmentStale: Bool { get }

  /// told the readiness as it is now, and then as it changes. If it has changed again before a listener's turn
  /// comes, that listener is only told the latest, which can be the same as it was told before. So it can be told
  /// `stalled` without ever being told `ready`: both mean there are features to use, so code that is waiting for the
  /// first ones should go on for either.
  @discardableResult
  func addReadinessListener(_ listener: @escaping (Readiness) -> Void) -> FeatureHubListener
  /// told once for each event, straight away if it has already happened
  @discardableResult
  func addConnectionEventListener(_ listener: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener
  /// told the keys of the features that have changed, been added or been removed
  @discardableResult
  func addFeaturesChangedListener(_ listener: @escaping (Set<String>) -> Void) -> FeatureHubListener
  /// told of every update as it arrives, whether or not it changes anything
  @discardableResult
  func addRawFeatureUpdateListener(_ listener: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener
}

// so that a FeatureRepository written before these existed still is one
public extension FeatureRepository {
  var connectionFailed: Bool { false }
  var environmentStale: Bool { false }

  @discardableResult
  func addReadinessListener(_ listener: @escaping (Readiness) -> Void) -> FeatureHubListener {
    FeatureHubListener()
  }

  @discardableResult
  func addConnectionEventListener(_ listener: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener {
    FeatureHubListener()
  }

  @discardableResult
  func addFeaturesChangedListener(_ listener: @escaping (Set<String>) -> Void) -> FeatureHubListener {
    FeatureHubListener()
  }

  @discardableResult
  func addRawFeatureUpdateListener(_ listener: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener {
    FeatureHubListener()
  }
}
