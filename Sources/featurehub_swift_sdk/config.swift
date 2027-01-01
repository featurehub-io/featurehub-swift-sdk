import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public protocol FeatureHubConfig {
  /// the apiKeys (or apiKey if using SSE) being requested from server
  var apiKeys: [String] { get }

  /// the base URL for accessing
  var baseUrl: String { get }

  /// the url that is the base for actually getting features
  var featuresUrl: String { get }

  var repository: FeatureRepository { get }

  func cacheTimeout(_ timoutInSeconds: Int) -> FeatureHubConfig

//  func useStreaming() -> FeatureHubConfig

  func start() -> ClientContext
  func newContext() -> ClientContext

  var clientEval: Bool { get }
}

struct RuntimeError: Error {
  let message: String

  init(_ message: String) {
    self.message = message
  }

  public var localizedDescription: String {
    message
  }
}

// so that any config can be asked about its connection
public extension FeatureHubConfig {
  /// the connection was rejected, or gave up, and there will be no more updates
  var connectionFailed: Bool { repository.connectionFailed }
  /// FeatureHub says the environment is stale, and there will be no more updates
  var environmentStale: Bool { repository.environmentStale }

  /// told once for each event, straight away if it has already happened
  @discardableResult
  func addConnectionEventListener(_ listener: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener {
    repository.addConnectionEventListener(listener)
  }
}

/// What a source of features other than FeatureHub is given to work with
public struct FeatureSourceTarget {
  /// where the features go
  public let receiver: FeatureReceiver
  /// true if the source needs to be told the context, as it gives us the features for it
  public let sendsContext: Bool
  /// to be sent with every request
  public let headers: [String: String]
  internal let receiverForContext: (String) -> FeatureReceiver

  /// A receiver for what is asked for with this header, the one `context_change` is given. Take a new one each time
  /// that is called. It ignores everything once the context has changed again, so an answer that comes late can't be
  /// taken for the new context's. Without it, `receiver` takes whatever it is given to be for the context as it is now.
  public func receiver(forContext header: String) -> FeatureReceiver {
    receiverForContext(header)
  }
}

/// How the SDK gets its features. Unless you choose otherwise it polls FeatureHub passively: when a feature
/// is used and they are more than 6 minutes old, it asks for them again.
public class EdgeFeatureHubConfig: FeatureHubConfig {
  var _apiKeys: [String] = []
  var _baseUrl: String
  var _featuresUrl: String
  // the timeout for polling passively if they don't choose anything
  static let defaultTimeout = 360
  private var _edgeProvider: ((_ repo: InternalFeatureRepository, _ config: FeatureHubConfig) -> EdgeService)?
  private var _http = HTTPOptions()
  // set if the features come from your own server, true if it is to be sent the context
  private let _snapshotContext: Bool?
  internal let _usage = UsagePlugins()
  private var _stores: [FeatureStore] = []
  var _repo: Repository?
  var _serverContext: ClientContext?
  var _edge: EdgeService?
  private var _closed = false
  // the application may ask for contexts from several threads at once, so the lazily created
  // repository, edge and server context are guarded to make sure only one of each is ever made
  private let lock = NSRecursiveLock()

  /// - Parameters:
  ///   - featurehubUrl: the url of your FeatureHub server
  ///   - apiKey: the API keys of the environments you want the features of. They have to be all client
  ///     evaluated (with a `*` in them) or all server evaluated.
  public init(_ featurehubUrl: String, _ apiKey: [String]) throws {
    _apiKeys = apiKey

    _baseUrl = featurehubUrl
    _featuresUrl = EdgeRequests(featurehubUrl).featuresUrl
    _snapshotContext = nil

    let clientKeys = apiKey.filter { $0.contains("*") }.count
    if clientKeys != 0 && clientKeys != apiKey.count {
      throw RuntimeError("API keys have to be all client evaluated or all server evaluated")
    }
  }

  /// Gets the features from your own server rather than from FeatureHub. It is only polled, passively unless
  /// you choose otherwise.
  /// - Parameters:
  ///   - featuresUrl: the whole url to ask for features
  ///   - sendContext: whether the server evaluates the features, so needs the context. If it doesn't then it
  ///     has to send the features' strategies.
  public init(featuresUrl: String, sendContext: Bool = true) throws {
    if SnapshotRequestor.url(featuresUrl, attributes: [:])?.host == nil {
      throw RuntimeError("The features url isn't a valid URL")
    }
    _baseUrl = featuresUrl
    _featuresUrl = featuresUrl
    _snapshotContext = sendContext
  }

  public var apiKeys: [String] {
    get {
      _apiKeys
    }
  }

  public var baseUrl: String {
    get {
      _baseUrl
    }
  }

  public var featuresUrl: String {
    get {
      _featuresUrl
    }
  }

  public var clientEval: Bool {
    get {
      _snapshotContext.map { !$0 } ?? _apiKeys.contains(where: { $0.contains("*") })
    }
  }

  // MARK: how to get features. These have to be used before asking for a context.

  private func useEdge(_ provider: @escaping (InternalFeatureRepository, FeatureHubConfig) -> EdgeService) {
    // the last one can hold something of the application's, so is let go once this is unlocked
    let last: ((InternalFeatureRepository, FeatureHubConfig) -> EdgeService)? = lock.synchronized {
      if _edge != nil {
        logger.warning("the connection has already started, so changing how it works has no effect")
      }
      defer { _edgeProvider = provider }
      return _edgeProvider
    }
    _ = last
  }

  private func usePolling(_ interval: Int, active: Bool) {
    useEdge { [unowned self] repo, config in
      UseBasedEdge(repo, config, interval, requestor: self.requestor(), active: active)
    }
  }

  private func requestor() -> FeatureRequestor {
    let http = lock.synchronized { _http }
    if let sendContext = _snapshotContext {
      return SnapshotRequestor(_baseUrl, sendContext: sendContext, options: http)
    }
    return DefaultFeatureRequestor(_baseUrl, options: http)
  }

  private func validate(_ interval: Int) throws {
    if interval != 0 && interval < UseBasedEdge.minimumInterval {
      throw RuntimeError("The interval for polling has to be 0 (only poll once) or at least \(UseBasedEdge.minimumInterval) seconds")
    }
  }

  /// Polls when a feature is used and it is this long since the last time. It is the same as
  /// `passivePolling`, except that an interval which isn't allowed is logged and the shortest one used.
  public func cacheTimeout(_ timeoutInSeconds: Int) -> FeatureHubConfig {
    var interval = timeoutInSeconds
    do {
      try validate(interval)
    } catch {
      interval = UseBasedEdge.minimumInterval
      logger.error("a cache timeout of \(timeoutInSeconds) isn't allowed, using \(interval). It has to be 0 (only poll once) or at least \(interval) seconds")
    }
    usePolling(interval, active: false)
    return self
  }

  /// Polls when a feature is used and it is this many seconds since the last time. 0 is to only poll once,
  /// otherwise it has to be at least 5.
  @discardableResult
  public func passivePolling(_ intervalInSeconds: Int) throws -> EdgeFeatureHubConfig {
    try validate(intervalInSeconds)
    usePolling(intervalInSeconds, active: false)
    return self
  }

  /// Polls each time this many seconds have passed. 0 is to only poll once, otherwise it has to be at least 5.
  @discardableResult
  public func activePolling(_ intervalInSeconds: Int) throws -> EdgeFeatureHubConfig {
    try validate(intervalInSeconds)
    usePolling(intervalInSeconds, active: true)
    return self
  }

  /// Keeps a connection open to FeatureHub, which sends each change as it is made. It can only be for one
  /// API key.
  /// - Parameters:
  ///   - reconnectPolicy: how long to wait before reconnecting
  ///   - readTimeout: how many seconds without hearing from FeatureHub before reconnecting. It can be silent for
  ///     5 minutes, so this should be longer.
  @discardableResult
  public func streaming(reconnectPolicy: ReconnectPolicy = ReconnectPolicy(), readTimeout: TimeInterval = 360) throws -> EdgeFeatureHubConfig {
    if _snapshotContext != nil {
      throw RuntimeError("Your own server can only be polled for features")
    }
    guard _apiKeys.count == 1 else {
      throw RuntimeError("Streaming needs exactly one API key")
    }
    if readTimeout <= 300 {
      logger.warning("FeatureHub can be silent for 5 minutes, so a read timeout of \(readTimeout) seconds will drop connections that are working")
    }

    useEdge { [unowned self] repo, _ in
      StreamingEdge(repo, host: self._baseUrl, apiKey: self._apiKeys[0], options: self.lock.synchronized { self._http },
        policy: reconnectPolicy, readTimeout: readTimeout)
    }
    return self
  }

  /// Streams the features with the default settings. If they can't be streamed that is logged, and they
  /// are polled for.
  public func useStreaming() -> FeatureHubConfig {
    do {
      try streaming()
    } catch {
      logger.error("features can't be streamed, so they will be polled for: \(error)")
    }
    return self
  }

  /// Gets the features from somewhere else entirely. The service gives them to the receiver it is passed:
  /// `poll()` is called when the first context is asked for and each time a feature is used,
  /// `context_change()` when the context has changed, if it is sent the context, and what it
  /// then asks for should go to `receiver(forContext:)`.
  /// It can call itself anything that doesn't end in `-store`, which says the features are only a store's.
  @discardableResult
  public func featureSource(_ source: @escaping (FeatureSourceTarget) -> EdgeService) -> EdgeFeatureHubConfig {
    useEdge { [unowned self] repo, _ in
      let receiver = SourceReceiver(self.repo)
      let target = FeatureSourceTarget(receiver: receiver, sendsContext: !self.clientEval, headers: self.lock.synchronized { self._http.headers },
        receiverForContext: { ContextReceiver(receiver, $0) })
      return SourceEdge(source(target), receiver)
    }
    return self
  }

  /// Extra headers to send with every request, for a gateway for example. The SDK's own can't be replaced.
  @discardableResult
  public func headers(_ headers: [String: String]) -> EdgeFeatureHubConfig {
    lock.synchronized { _http.headers = headers }
    return self
  }

  /// How connections are made, to use a proxy or different timeouts for example
  @discardableResult
  public func sessionConfiguration(_ configuration: URLSessionConfiguration) -> EdgeFeatureHubConfig {
    lock.synchronized { _http.sessionConfiguration = configuration }
    return self
  }

  /// Uses the features the store holds until there are some from FeatureHub, and lets it follow them
  /// from then on. Once the config is closed it isn't used.
  @discardableResult
  public func featureStore(_ store: FeatureStore) -> EdgeFeatureHubConfig {
    if lock.synchronized({ _closed }) {
      return self
    }
    let hub = _snapshotContext == nil
    do {
      try store.attach(FeatureStoreTarget(receiver: repo, repository: repo, host: hub ? _baseUrl : nil,
        apiKey: hub ? _apiKeys.first : nil, featuresUrl: hub ? nil : _baseUrl, sendsContext: !clientEval,
        currentHeader: { [weak self] in
          self?.lock.synchronized { self?._serverContext as? BaseClientContext }?.evaluationAttributes.header
        }))
      let closed: Bool = lock.synchronized {
        if !_closed { _stores.append(store) }
        return _closed
      }
      // closed while it was attaching, so nothing else will
      if closed {
        store.close()
      }
    } catch {
      logger.error("couldn't attach a feature store, carrying on without it: \(kind(of: error))")
    }
    return self
  }

  internal func useRest(_ timeoutInSeconds: Int, requestor: FeatureRequestor, active: Bool = false) {
    useEdge { repo, config in
      UseBasedEdge(repo, config, timeoutInSeconds, requestor: requestor, active: active)
    }
  }

  // MARK: usage

  @discardableResult
  public func usagePlugin(_ plugin: UsagePlugin) -> EdgeFeatureHubConfig {
    _usage.add(plugin)
    return self
  }

  /// Gives the usage plugins something the context's user has done
  public func recordUsage(_ name: String, context: ClientContext, params: [String: Any] = [:]) {
    recordUsage(name, attributes: (context as? BaseClientContext)?.evaluationAttributes ?? EvaluationAttributes(), params: params)
  }

  // MARK: features

  internal var repo: Repository {
    get {
      lock.synchronized {
        if _repo == nil {
          _repo = Repository()
        }

        return _repo!
      }
    }
  }

  public var repository: FeatureRepository {
    get {
      repo
    }
  }

  internal var closedForGood: Bool {
    lock.synchronized { _closed }
  }

  /// the polling that is going on, nil if there isn't any (yet)
  internal var polling: UseBasedEdge? {
    lock.synchronized { _edge as? UseBasedEdge }
  }

  internal func getEdge() -> EdgeService {
    lock.synchronized {
      if let edge = _edge {
        return edge
      }
      if _closed {
        let edge = ClosedEdge()
        _edge = edge
        return edge
      }

      if _edgeProvider == nil {
        usePolling(EdgeFeatureHubConfig.defaultTimeout, active: false)
      }
      let edge = _edgeProvider!(repo, self)
      _edge = edge

      // otherwise the first context to be built asks for its features
      if clientEval {
        Task.detached(operation: { // background this update
          await edge.poll()
        })
      }

      return edge
    }
  }

  public func newContext() -> ClientContext {
    if clientEval {
      return ClientEvalFeatureContext(repo, getEdge())
    }

    return lock.synchronized {
      if (_serverContext == nil) {
        _serverContext = ServerEvalFeatureContext(repo, getEdge())
      }

      return _serverContext!
    }
  }

  /// Connects, in the background. With an interval of 0 the features are only asked for once, so if that failed calling
  /// this again asks once more.
  public func start() -> ClientContext {
    if clientEval { // otherwise building the context asks
      polling?.askAgainIfGivenUp()
    }
    let ctx = newContext()

    Task.detached(operation: { // background this update
      do {
        if let ctx = ctx as? ServerEvalFeatureContext {
          _ = try await ctx.build(connecting: true)
        } else {
          try await ctx.build()
        }
      } catch {
        // there is nobody to throw it to
        logger.error("the context hasn't been changed. \(kind(of: error))")
      }
    })

    return ctx
  }

  /// Waits until there are features to use, or there never will be any
  /// - Returns: the readiness, which is `.notReady` if it took longer than the timeout
  @discardableResult
  public func waitForReadiness(timeoutInSeconds: TimeInterval = 10) async -> Readiness {
    let repo = self.repo
    let waiter = OneShot()
    let look = { [weak repo] in
      if repo?.readiness != .notReady {
        waiter.fire()
      }
    }
    let listener = repo.addOwnListener(look)
    look()
    let asking = askAgainWhileWaiting()
    await waiter.wait(timeoutInSeconds)
    asking?.cancel()
    listener.cancel()
    return repo.readiness
  }

  /// Stops getting updates, for good. The features that have been received can still be used.
  public func close() {
    markClosed()()
  }

  /// It is closed at once, and what this returns closes the connection and the stores. They can be the application's
  /// own, so nothing should be locked when that is called.
  internal func markClosed() -> () -> Void {
    let (edge, stores): (EdgeService?, [FeatureStore]) = lock.synchronized {
      _closed = true
      defer { _stores = [] }
      return (_edge, _stores)
    }
    return {
      if let polling = edge as? UseBasedEdge {
        polling.closeForGood()
      } else {
        edge?.close()
      }
      stores.forEach { $0.close() }
    }
  }
}

/// for a config that was closed before it had connected
private final class ClosedEdge: EdgeService {
  func poll() async {}
  func context_change(_ newHeader: String) async {}
  func close() {}
}

/// Passes on what the application's own source of features gives us. Once the context has changed, features
/// that arrive before the source has been told are for the old one, so mustn't be taken as the new one's.
private final class SourceReceiver: FeatureReceiver {
  let repo: Repository
  private let lock = NSLock()
  // context changes that the source hasn't been told of yet
  private var pending = 0
  // the header of the last one it was told of, and how many times that has changed
  private var header = ""
  private var contexts = 0

  init(_ repo: Repository) {
    self.repo = repo
  }

  func contextChangeQueued() {
    lock.synchronized { pending += 1 }
  }

  func tellingSource(_ newHeader: String) {
    lock.synchronized {
      pending = max(0, pending - 1)
      if header != newHeader {
        header = newHeader
        contexts += 1
      }
    }
  }

  /// which context has the header, nil if it isn't the one there is now
  func context(_ wanted: String) -> Int? {
    lock.synchronized { wanted == header ? contexts : nil }
  }

  func ifCurrent(_ block: () -> Void) {
    ifCurrent(lock.synchronized { contexts }, block)
  }

  func ifCurrent(_ context: Int?, _ block: () -> Void) {
    lock.synchronized {
      if pending == 0 && context == contexts {
        block()
      }
    }
  }

  func receive(features: [FeatureState], source: String) {
    ifCurrent { repo.receive(features: features, source: source) }
  }

  func receive(feature: FeatureState, source: String) {
    ifCurrent { repo.receive(feature: feature, source: source) }
  }

  func receive(deleted: FeatureState, source: String) {
    ifCurrent { repo.receive(deleted: deleted, source: source) }
  }

  // these are about the source, whatever the context
  func receiveFailure() {
    repo.receiveFailure()
  }

  func markEnvironmentStale() {
    repo.markEnvironmentStale()
  }
}

/// Passes on what is for one context, for as long as that is the context
private final class ContextReceiver: FeatureReceiver {
  private let receiver: SourceReceiver
  // the header isn't enough, as the context can change to another and back
  private let context: Int?

  init(_ receiver: SourceReceiver, _ header: String) {
    self.receiver = receiver
    context = receiver.context(header)
  }

  func receive(features: [FeatureState], source: String) {
    receiver.ifCurrent(context) { receiver.repo.receive(features: features, source: source) }
  }

  func receive(feature: FeatureState, source: String) {
    receiver.ifCurrent(context) { receiver.repo.receive(feature: feature, source: source) }
  }

  func receive(deleted: FeatureState, source: String) {
    receiver.ifCurrent(context) { receiver.repo.receive(deleted: deleted, source: source) }
  }

  // the end of one context's features says nothing about the next's
  func receiveFailure() {
    receiver.ifCurrent(context) { receiver.repo.receiveFailure() }
  }

  func markEnvironmentStale() {
    receiver.ifCurrent(context) { receiver.repo.markEnvironmentStale() }
  }
}

/// the application's own source of features, which isn't asked for any once it is closed
private final class SourceEdge: EdgeService, ContextChangeAware {
  private let source: EdgeService
  private let receiver: SourceReceiver
  private let lock = NSLock()
  private var closed = false
  // the context change that the source is dealing with
  private var changing: OneShot?

  init(_ source: EdgeService, _ receiver: SourceReceiver) {
    self.source = source
    self.receiver = receiver
  }

  func contextChangeQueued() {
    receiver.contextChangeQueued()
  }

  private var isOpen: Bool {
    lock.synchronized { !closed }
  }

  func poll() async {
    if isOpen {
      await source.poll()
    }
  }

  func context_change(_ newHeader: String) async {
    let finished = OneShot()
    let open: Bool = lock.synchronized {
      if !closed { changing = finished }
      return !closed
    }
    if open {
      Task {
        // it may have been closed before this had its turn
        if isOpen {
          // not before now, as until the source is told what it gives us is for the old context
          receiver.tellingSource(newHeader)
          await source.context_change(newHeader)
        }
        finished.fire()
      }
      await finished.wait() // closing ends this too
    }
  }

  func close() {
    let first: Bool = lock.synchronized {
      defer { closed = true }
      changing?.fire()
      return !closed
    }
    if first {
      source.close()
    }
  }
}
