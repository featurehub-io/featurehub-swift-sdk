import Foundation

/// How long to wait before reconnecting a stream that has failed. Each failure in a row waits longer.
public struct ReconnectPolicy {
  /// after the network fails, or the stream is dropped. The server may ask for a different time.
  public var networkErrorDelay: TimeInterval
  /// after the server answers with an error
  public var serverErrorDelay: TimeInterval
  /// how much longer to wait after each failure than the one before
  public var backoffMultiplier: Double
  /// the longest to wait however many failures there have been
  public var maximumDelay: TimeInterval
  /// how many failures in a row before giving up for good, nil is to never give up
  public var maximumAttempts: Int?
  /// whether to try again after a status. By default it is any but a 4xx, which says our request is
  /// wrong.
  public var shouldRetryStatus: (Int) -> Bool

  public init(networkErrorDelay: TimeInterval = 3, serverErrorDelay: TimeInterval = 30, backoffMultiplier: Double = 2,
              maximumDelay: TimeInterval = 300, maximumAttempts: Int? = nil,
              shouldRetryStatus: @escaping (Int) -> Bool = { !(400..<500).contains($0) }) {
    self.networkErrorDelay = networkErrorDelay
    self.serverErrorDelay = serverErrorDelay
    self.backoffMultiplier = backoffMultiplier
    self.maximumDelay = maximumDelay
    self.maximumAttempts = maximumAttempts
    self.shouldRetryStatus = shouldRetryStatus
  }

  // whatever the policy or the server says, we don't hammer the server
  internal static let minimumDelay: TimeInterval = 0.1
  internal static let minimumServerRetry: TimeInterval = 1

  internal func delay(failures: Int, serverError: Bool, serverRetry: TimeInterval?) -> TimeInterval {
    let base = serverError ? serverErrorDelay : serverRetry.map { max($0, ReconnectPolicy.minimumServerRetry) } ?? networkErrorDelay
    let delay = base * pow(max(backoffMultiplier, 1), Double(max(failures - 1, 0)))
    return max(min(delay, maximumDelay), ReconnectPolicy.minimumDelay)
  }
}

/// Keeps a connection open to FeatureHub, which sends each change as it is made
internal final class StreamingEdge: EdgeService, ContextChangeAware, @unchecked Sendable {
  /// FeatureHub can be silent for up to 5 minutes before it ends a connection, so it isn't lost until
  /// after that
  static let defaultReadTimeout: TimeInterval = 360
  // how long building a context waits for its features
  private let contextTimeout: TimeInterval

  // all of the state below is only used on this queue
  private let queue = DispatchQueue(label: "io.featurehub.stream")
  private let repo: InternalFeatureRepository
  private let requests: EdgeRequests
  private let apiKey: String
  private let options: HTTPOptions
  private let policy: ReconnectPolicy
  private let readTimeout: TimeInterval
  // FeatureHub never ends a connection itself in less time than this, so if one does end something in
  // between has ended it
  private let shortConnection: TimeInterval

  private var header: String?
  private var parser = EventStreamParser()
  private var connection: EventStreamConnection?
  // each connection (and each wait for one) has a new number, so anything from an old one can be ignored
  private var attempt = 0
  private var startedAt = DispatchTime.now()
  private var started = false
  private var stopped = false
  private var pendingContextChanges = 0
  private var failures = 0
  private var shortConnections = 0
  // the wait the server last asked for
  private var serverRetry: TimeInterval?
  private var saidBye = false
  private var resetDue = false
  // there was a change we couldn't read. If we said we had the events since then FeatureHub would never send
  // it again, so until we have all of the features we don't. Nor do we after the context changes, as what arrives
  // before all of its features isn't used.
  private var missedChange = false
  private var waiters: [Int: CheckedContinuation<Void, Never>] = [:]
  private var nextWaiter = 0

  init(_ repo: InternalFeatureRepository, host: String, apiKey: String, options: HTTPOptions, policy: ReconnectPolicy,
       readTimeout: TimeInterval = StreamingEdge.defaultReadTimeout, shortConnection: TimeInterval = 10,
       contextTimeout: TimeInterval = 30) {
    self.repo = repo
    requests = EdgeRequests(host)
    self.apiKey = apiKey
    self.options = options
    self.policy = policy
    self.readTimeout = readTimeout
    self.shortConnection = shortConnection
    self.contextTimeout = contextTimeout
  }

  deinit {
    connection?.cancel()
    waiters.values.forEach { $0.resume() }
  }

  // MARK: EdgeService

  /// connects, if it hasn't already
  func poll() async {
    queue.async {
      // a change of context connects, and this would be without it
      if !self.started && self.pendingContextChanges == 0 {
        self.connect()
      }
    }
  }

  func contextChangeQueued() {
    queue.sync {
      pendingContextChanges += 1
      // the features for the context before it are ignored from now on, so nothing should wait for them
      resumeWaiters()
    }
  }

  func context_change(_ newHeader: String) async {
    await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
      queue.async {
        self.pendingContextChanges = max(0, self.pendingContextChanges - 1)

        // the next change is already here, so leave it to connect
        if self.stopped || self.pendingContextChanges > 0 {
          return continuation.resume()
        }

        self.header = newHeader.isEmpty ? nil : newHeader
        // this says which features we have, and we don't have any for the new context
        self.parser = EventStreamParser()
        self.missedChange = true
        self.failures = 0
        self.resumeWaiters()
        self.wait(continuation)
        self.connect()
      }
    }
  }

  func close() {
    queue.async {
      self.stop()
    }
  }

  // MARK: waiting for features

  private func wait(_ continuation: CheckedContinuation<Void, Never>) {
    nextWaiter += 1
    let id = nextWaiter
    waiters[id] = continuation
    queue.asyncAfter(deadline: .now() + contextTimeout) { [weak self] in
      self?.waiters.removeValue(forKey: id)?.resume()
    }
  }

  private func resumeWaiters() {
    let waiting = waiters.values
    waiters = [:]
    waiting.forEach { $0.resume() }
  }

  // MARK: the connection

  private func stop() {
    stopped = true
    attempt += 1
    connection?.cancel()
    connection = nil
    resumeWaiters()
  }

  private func fail(_ reason: String) {
    logger.error("the FeatureHub stream has failed and won't be tried again: \(reason)")
    repo.notify(status: .failure)
    stop()
  }

  private func connect() {
    if stopped {
      return
    }

    started = true
    attempt += 1
    let attempt = self.attempt
    connection?.cancel()
    connection = nil

    let sha = EvaluationAttributes.contextSha(header)
    guard let url = requests.stream(apiKey: apiKey, contextSha: sha) else {
      return fail("the FeatureHub url isn't a valid URL")
    }

    let request = options.request(url, [
      "Accept": "text/event-stream",
      "Cache-Control": "no-cache",
      "x-featurehub": header,
      "Last-Event-ID": parser.lastEventId
    ])

    // an event that was only half there when the last connection ended is lost with it
    parser = EventStreamParser(lastEventId: parser.lastEventId)
    startedAt = .now()
    saidBye = false
    resetDue = false
    logger.trace("connecting to the FeatureHub stream")

    connection = EventStreamConnection(request, configuration: options.sessionConfiguration, readTimeout: readTimeout, queue: queue,
      onData: { [weak self] data in
        guard let self = self else {
          return
        }
        // the parser is changed as it goes, so work on our own copy
        var parser = self.parser
        parser.feed(data) { parser, event in
          if self.attempt == attempt {
            self.received(event)
            if self.missedChange {
              parser.forgetLastEventId()
            }
            self.parser = parser
          }
        }
        if self.attempt == attempt {
          self.parser = parser
        }
      },
      onEnd: { [weak self] reason in
        if let self = self, self.attempt == attempt {
          self.ended(reason)
        }
      })

    // what a connection has earned only counts once it has lasted
    queue.asyncAfter(deadline: startedAt + shortConnection) { [weak self] in
      if let self = self, self.attempt == attempt, self.connection != nil {
        self.shortConnections = 0
        if self.resetDue {
          self.failures = 0
        }
      }
    }
  }

  private var elapsed: TimeInterval {
    Double(DispatchTime.now().uptimeNanoseconds - startedAt.uptimeNanoseconds) / 1_000_000_000
  }

  private func received(_ event: ServerSentEvent) {
    // the context is about to change, so this is for the old one
    if pendingContextChanges > 0 {
      return
    }

    guard let state = SSEResultState(rawValue: event.name) else {
      return
    }

    if state != .failure && state != .error {
      if elapsed >= shortConnection {
        failures = 0
      } else {
        resetDue = true
      }
    }

    let data = Data(event.data.utf8)
    switch state {
    case .features:
      do {
        repo.updateFeatures(try JSONDecoder().decode([LenientFeatureState].self, from: data).compactMap { $0.feature })
        missedChange = false
        resumeWaiters()
      } catch {
        logger.warning("ignoring features from FeatureHub that aren't a list: \(kind(of: error))")
        missedChange = true
      }
    case .feature:
      if let feature = try? JSONDecoder().decode(LenientFeatureState.self, from: data).feature {
        repo.updateFeature(feature)
      } else if !isObject(data) {
        missedChange = true
      }
    case .deleteFeature:
      if let feature = try? JSONDecoder().decode(DeletedFeature.self, from: data) {
        repo.deleteFeature(feature.state)
      } else {
        logger.warning("ignoring the deletion of a feature that can't be read")
        missedChange = missedChange || !isObject(data)
      }
    case .bye:
      saidBye = true
      repo.notify(status: .bye)
    case .failure:
      fail("FeatureHub rejected it")
    case .config:
      // that it is there at all is what matters, whatever its value
      if let config = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any], config["edge.stale"] != nil {
        repo.markEnvironmentStale()
        stop()
      }
    case .ack, .error:
      break // an ack may be a heartbeat, whose data isn't an object
    }
  }

  private func ended(_ reason: EventStreamConnection.End) {
    connection = nil
    // the context is about to change, which connects again. Whatever this one was told was for the old one.
    if pendingContextChanges > 0 {
      attempt += 1
      return
    }

    var serverError = false
    var description = ""
    var opened = true

    switch reason {
    case .status(let status):
      if !policy.shouldRetryStatus(status) {
        return fail("FeatureHub answered with \(status)")
      }
      serverError = true
      opened = false
      description = "FeatureHub answered with \(status)"
    case .dropped(let text):
      description = text
    }

    let lasted = elapsed >= shortConnection
    if saidBye && lasted {
      failures = 0
    } else {
      failures += 1
      logger.debug("the FeatureHub stream was lost: \(description)")
      if !saidBye {
        repo.notify(status: .bye)
      }
    }

    if opened && !lasted {
      shortConnections += 1
      if shortConnections == 3 {
        logger.warning("something between here and FeatureHub is ending its event streams early. They must not be cached.")
      }
    }

    // the features aren't coming on this connection
    resumeWaiters()

    if let maximum = policy.maximumAttempts, failures >= maximum {
      return fail("it has failed \(failures) times in a row")
    }

    // a new number means nothing left over from that connection counts
    attempt += 1
    let waiting = attempt
    serverRetry = parser.retry ?? serverRetry
    let delay = policy.delay(failures: failures, serverError: serverError, serverRetry: serverRetry)
    queue.asyncAfter(deadline: .now() + delay) { [weak self] in
      if let self = self, self.attempt == waiting {
        self.connect()
      }
    }
  }
}

// a feature we can't use was still received, unlike an event that was cut off
private func isObject(_ data: Data) -> Bool {
  (try? JSONSerialization.jsonObject(with: data)) is [String: Any]
}
