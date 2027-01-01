///
/// FeatureHub: Usage based edge. This service holds an update interval
/// which can be overridden by the server. It requests state by calling the
/// GET api if the interval has expired.
///
/// This concept is based on the same one from the Dart API and is intended for Mobile usage.
///

import AnyCodable
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

internal protocol FeatureRequestor {
  func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>?
}

// a requestor which sends the context's attributes themselves
internal protocol ContextFeatureRequestor: FeatureRequestor {
  func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?,
                        attributes: [String: [String]]) async -> Response<[FeatureEnvironmentCollection]>?
}

internal final class DefaultFeatureRequestor: FeatureRequestor {
  private let requests: EdgeRequests
  private let options: HTTPOptions
  private let client: HTTPClient

  public init(_ baseUrl: String, options: HTTPOptions = HTTPOptions()) {
    requests = EdgeRequests(baseUrl)
    self.options = options
    client = HTTPClient(options)
  }

  internal func request(apiKeys: [String], contextSha: String?, etag: String?, header: String?) -> URLRequest? {
    requests.poll(apiKeys: apiKeys, contextSha: contextSha ?? "0").map {
      options.request($0, ["Accept": "application/json", "If-None-Match": etag, "x-featurehub": header])
    }
  }

  // nil if there was no response, or none we can use, in which case it is worth asking again later
  func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>? {
    guard let request = request(apiKeys: apiKeys, contextSha: contextSha, etag: etag, header: header) else {
      logger.error("the FeatureHub url isn't a valid URL")
      return nil
    }

    do {
      let reply = try await client.send(request)
      let status = reply.response.statusCode
      // only these have features. Anything else in one of them isn't from FeatureHub, so throws
      let environments = status == 200 || status == 236 ? try decodeEnvironments(reply.body) : []
      return Response(response: reply.response, body: environments, bodyData: reply.body)
    } catch {
      if Task.isCancelled { // the context has changed, so it isn't wanted
        return nil
      }
      logger.warning("couldn't get features from FeatureHub, it will be asked again later: \(kind(of: error))")
      return nil
    }
  }
}

// an edge that wants to know as soon as a context change is on its way, before it is sent
internal protocol ContextChangeAware {
  func contextChangeQueued()
}

/// Polls for features. Passively, it asks when a feature is used and it hasn't asked for a while. Actively,
/// it asks again each time that long has passed.
internal class UseBasedEdge: EdgeService, ContextChangeAware, ContextAttributesAware {
  /// the server may ask for a different interval, but not for less than this
  static let minimumInterval = 5

  // poll() can be called from several tasks at once (the config, each context's used() and
  // context_change), so every access to the state below is serialised. The lock is never held
  // across an await.
  private let lock = NSRecursiveLock()
  let _repo: InternalFeatureRepository
  // not the config itself, which holds us
  private let _apiKeys: [String]
  let _requestor: FeatureRequestor
  private let _active: Bool
  // what we were configured with, and what the server has asked for instead
  private let _configuredTimeout: Double
  var _timeoutInSeconds: Double
  var _initialized: Bool = false
  // there is nothing more to come from the server
  var _stopped: Bool = false
  // the application has finished with us
  private var _closed: Bool = false
  private var _nextPoll: Task<Void, Never>?
  var _header: String?
  private var _attributes: [String: [String]] = [:]
  var _cacheTimeout: Date
  var _contextSha: String = "0"
  var _callActive: Bool = false
  var _etag: String? = nil
  // bumped whenever the context is changing, so we can tell when a response is for an old context
  private var _contextGeneration: Int = 0
  // context changes that have been queued but haven't reached context_change yet
  private var _pendingContextChanges: Int = 0
  // the context change that is waiting for its features, until there is a newer one
  private var _contextWaiter: OneShot?
  // the request that currently owns _callActive
  private var _requestCount: Int = 0
  private var _activeRequest: Int?
  // the last request made, which is cancelled once the context changes
  private var _asking: Task<Response<[FeatureEnvironmentCollection]>?, Never>?
  // the only request there will be for the context has failed, and who to tell of that
  private var _givenUp = false
  private var _onGivenUp: (() -> Void)?

  public init(_ repo: InternalFeatureRepository, _ config: FeatureHubConfig, _ timeoutInSeconds: Int?,
              requestor: FeatureRequestor? = nil, active: Bool = false) {
    _repo = repo
    _apiKeys = config.apiKeys
    _active = active
    _configuredTimeout = Double(timeoutInSeconds ?? 300)
    _timeoutInSeconds = _configuredTimeout
    _cacheTimeout = Date() - _timeoutInSeconds - 1  // ensure the cache is already timed out
    _requestor = requestor ?? DefaultFeatureRequestor(config.baseUrl)
  }

  deinit {
    _nextPoll?.cancel()
  }

  var canStart: Bool {
    get {
      lock.synchronized { !_stopped }
    }
  }

  internal func ensureCacheExpired() {
    lock.synchronized {
      _initialized = true
      _cacheTimeout = Date() - _timeoutInSeconds - 1
    }
  }

  internal func ensureCacheNotExpired() {
    lock.synchronized {
      _initialized = true
      _cacheTimeout = Date() + (_timeoutInSeconds/2)
    }
  }

  internal var timeoutInSeconds: Double {
    get {
      lock.synchronized { _timeoutInSeconds }
    }
  }

  internal var etag: String? {
    get  {
      lock.synchronized { _etag }
    }

    set {
      lock.synchronized { _etag = newValue }
    }
  }

  internal var hasGivenUp: Bool {
    lock.synchronized { _givenUp }
  }

  internal var onGivenUp: (() -> Void)? {
    get { lock.synchronized { _onGivenUp } }
    set { lock.synchronized { _onGivenUp = newValue } }
  }

  /// how many seconds until a poll makes a request, nil if one never will or they are made without being asked for
  internal var timeUntilAskingAgain: TimeInterval? {
    lock.synchronized {
      if _active || _stopped || _closed || _timeoutInSeconds <= 0 {
        return nil
      }
      if _callActive || !_initialized || _pendingContextChanges > 0 {
        return 0.25 // see how that went
      }
      return max(_cacheTimeout.timeIntervalSinceNow, 0) + 0.05
    }
  }

  /// the first request is for whatever starts us, as it knows the context
  internal func pollIfStarted() async {
    if lock.synchronized({ _initialized }) {
      await poll()
    }
  }

  /// The application is starting again, so asks once more if the only request there was to be has failed
  internal func askAgainIfGivenUp() {
    let request: PollRequest? = lock.synchronized {
      _givenUp && !_stopped && !_closed && !_callActive && _pendingContextChanges == 0 ? claimRequest() : nil
    }
    if let request = request {
      Task { await perform(request) }
    }
  }

  private struct PollRequest {
    let id: Int
    let generation: Int
    let contextSha: String
    let etag: String?
    let header: String?
    let attributes: [String: [String]]
  }

  // callers must hold the lock
  private func claimRequest() -> PollRequest {
    _initialized = true
    _callActive = true
    _givenUp = false
    _requestCount += 1
    _activeRequest = _requestCount

    return PollRequest(id: _requestCount, generation: _contextGeneration, contextSha: _contextSha, etag: _etag, header: _header, attributes: _attributes)
  }

  // decides whether we should make a request and if so claims it
  private func startPoll() -> PollRequest? {
    lock.synchronized {
      // they set the timeout to zero, so we don't ask again
      if (_initialized && _timeoutInSeconds == 0) {
        return nil
      }

      // once started, active polling looks after itself
      if _active && _initialized {
        return nil
      }

      // the context is about to change, so its request is the one worth making
      if _pendingContextChanges > 0 {
        return nil
      }

      // if the cache timeout < current date, then it will be order ascending and we should poll
      if _stopped || _closed || _callActive || (_initialized && (_cacheTimeout.compare(Date()) != ComparisonResult.orderedAscending)) {
        return nil
      }

      return claimRequest()
    }
  }

  func poll() async {
    if let request = startPoll() {
      await perform(request)
    }
  }

  private func perform(_ request: PollRequest) async {
    let requestor = _requestor
    let apiKeys = _apiKeys
    let asking: Task<Response<[FeatureEnvironmentCollection]>?, Never>? = lock.synchronized {
      // the context may have changed since, and a request for the old one mustn't follow the new one's
      if request.generation != _contextGeneration {
        if _activeRequest == request.id {
          _activeRequest = nil
          _callActive = false
        }
        return nil
      }
      logger.trace("asking for the features")
      let asking = Task {
        if let requestor = requestor as? ContextFeatureRequestor {
          return await requestor.getFeatureStates(apiKeys: apiKeys, contextSha: request.contextSha,
            etag: request.etag, header: request.header, attributes: request.attributes)
        }
        return await requestor.getFeatureStates(apiKeys: apiKeys, contextSha: request.contextSha,
          etag: request.etag, header: request.header)
      }
      _asking = asking
      return asking
    }
    guard let asking = asking else {
      return
    }
    let response = await asking.value

    let onGivenUp: (() -> Void)? = lock.synchronized {
      defer {
        // a context change may have handed _callActive to a newer request, in which case it isn't ours to release
        if _activeRequest == request.id {
          _activeRequest = nil
          _callActive = false
          _asking = nil

          if !_stopped {
            calculateNextTimerPeriod()
            scheduleNextPoll()
          }
        }
      }

      // the context changed while we were waiting, so these features are for the old context and
      // the request made for the new one will bring the right ones
      if request.generation != _contextGeneration {
        logger.trace("context changed during REST request, ignoring result")
        return nil
      }

      if let response = response, process(response) {
        return nil
      }
      _givenUp = _timeoutInSeconds == 0 && !_stopped
      return _givenUp ? _onGivenUp : nil
    }
    onGivenUp?()
  }

  func contextChangeQueued() {
    lock.synchronized {
      _pendingContextChanges += 1
      _givenUp = false
      // anything in flight is now for a context on its way out, so don't hold up the new one waiting for it
      _contextGeneration += 1
      _asking?.cancel()
      _contextWaiter?.fire()
      _contextWaiter = nil
    }
  }

  // callers must hold the lock. The repository has its own lock and never calls back into the
  // edge, so telling it under ours keeps it in order with context changes. Returns false if it failed, and may not
  // if it is asked again.
  private func process(_ response: Response<[FeatureEnvironmentCollection]>) -> Bool {
    logger.trace("REST status is \(response.statusCode)")

    switch response.statusCode {
    case 200, 236:
      _etag = header("etag", in: response)
      determineInterval(response.body)

      // all of the environments are one set of features, as any that aren't in a set are removed
      let features = response.body.flatMap { $0.features ?? [] }
      if features.isEmpty {
        _repo.empty()
      } else {
        _repo.updateFeatures(features)
      }

      if response.statusCode == 236 {
        _stopped = true
        _repo.markEnvironmentStale()
      }
    case 304:
      break // not modified, so the features and the etag we have are still right
    case 400..<500:
      logger.error("the request for features was rejected with \(response.statusCode), and won't be made again")
      _stopped = true
      _repo.notify(status: SSEResultState.failure)
    default:
      logger.warning("the request for features failed with \(response.statusCode), it will be made again later")
      return false
    }
    return true
  }

  // header names are case insensitive, and HTTPURLResponse hands them back as e.g. "Etag"
  private func header(_ name: String, in response: Response<[FeatureEnvironmentCollection]>) -> String? {
    response.header.first(where: { $0.key.caseInsensitiveCompare(name) == .orderedSame })?.value
  }

  // each environment can ask to be polled at its own interval, and gets it for as long as it asks. Zero is
  // to only poll once, whatever the server would like.
  private func determineInterval(_ environments: [FeatureEnvironmentCollection]) {
    if _configuredTimeout != 0 {
      let asked = environments.compactMap { $0.pollInterval }.filter { $0 >= UseBasedEdge.minimumInterval }.min()
      _timeoutInSeconds = asked.map { Double($0) } ?? _configuredTimeout
    }
  }

  private func calculateNextTimerPeriod() {
    _cacheTimeout = Date() + _timeoutInSeconds
  }

  // callers must hold the lock. This is from the end of a request, so a slow server isn't asked any more
  // often than the interval
  private func scheduleNextPoll() {
    if !_active || _closed || _timeoutInSeconds <= 0 {
      return
    }

    _nextPoll?.cancel()
    let wait = UInt64(_timeoutInSeconds * 1_000_000_000)
    _nextPoll = Task { [weak self] in
      try? await Task.sleep(nanoseconds: wait)
      if !Task.isCancelled {
        await self?.pollAgain()
      }
    }
  }

  private func pollAgain() async {
    let request: PollRequest? = lock.synchronized {
      // whatever is already on its way will schedule the next one
      _stopped || _closed || _callActive || _pendingContextChanges > 0 ? nil : claimRequest()
    }
    if let request = request {
      await perform(request)
    }
  }

  func context_change(_ newHeader: String) async {
    await context_change(newHeader, attributes: [:])
  }

  func context_change(_ newHeader: String, attributes: [String: [String]]) async {
    let answered = OneShot()
    let request: PollRequest? = lock.synchronized {
      if _pendingContextChanges > 0 {
        _pendingContextChanges -= 1
      }

      // even when the header is the one we already have, the change was queued and so anything in
      // flight has been discarded and the repository told it isn't ready, so we still ask again
      if _stopped {
        return nil
      }

      // the header is sent with each request
      _header = newHeader.isEmpty ? nil : newHeader
      _contextSha = EvaluationAttributes.contextSha(_header)
      _attributes = attributes

      // the etag was for the old context's features
      _etag = nil
      _contextGeneration += 1
      _asking?.cancel()
      // override  the  call active to allow for a second inflight request
      _activeRequest = nil
      _callActive = false
      _initialized = true
      // force a poll to happen as the header changed so the state will have changed
      _cacheTimeout = Date() - _timeoutInSeconds - 1

      // a newer context is already on its way, so let its change make the request
      if _pendingContextChanges > 0 {
        return nil
      }

      _contextWaiter = answered
      // claim the request now so a poll() from elsewhere can't take it before we make it
      return claimRequest()
    }

    if let request = request {
      Task {
        await perform(request)
        answered.fire()
      }
      await answered.wait()
    }
  }

  // a new context still gets its features
  func close() {
    lock.synchronized {
      _closed = true
      _nextPoll?.cancel()
    }
  }

  // the config is closed, so nothing is to be asked for again
  func closeForGood() {
    lock.synchronized {
      _stopped = true
      close()
      _contextWaiter?.fire()
      _contextWaiter = nil
    }
  }
}
