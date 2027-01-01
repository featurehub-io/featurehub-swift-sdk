import Foundation

/// The connection that updates the features has stopped for good. The features it had already sent can
/// still be used, but they won't be updated again.
public enum ConnectionEvent {
  /// it was rejected (the API key isn't valid, for example) or has run out of attempts to reconnect
  case connectionFailed
  /// FeatureHub says the environment is stale and will not be updated any more
  case environmentStale
}

/// Where features came from
public enum FeatureSource {
  /// FeatureHub, or whatever stands in for it
  public static let featureHub = "featurehub-edge"

  /// Whether they are from a store, which has a name that ends in `-store`. Anything else is FeatureHub, or stands in
  /// for it, and is believed over a store.
  public static func isStore(_ source: String) -> Bool {
    source.hasSuffix("-store")
  }
}

/// A change to the features as it arrived, before the repository decides what to do with it
public enum RawFeatureUpdate {
  /// all of the features there are, replacing any there were
  case features([FeatureState], source: String)
  case feature(FeatureState, source: String)
  case deleted(FeatureState, source: String)
}

/// A listener that has been added. It is told of events until `cancel()` is called, whether or not this
/// is kept.
public final class FeatureHubListener {
  private let lock = NSLock()
  private var onCancel: (() -> Void)?

  internal init(_ onCancel: (() -> Void)? = nil) {
    self.onCancel = onCancel
  }

  /// stop being told of events. One that is already on its way may still arrive.
  public func cancel() {
    let cancel: (() -> Void)? = lock.synchronized {
      defer { onCancel = nil }
      return onCancel
    }
    cancel?()
  }
}

/// The listeners for one kind of event. They are application code, so are called from a queue of their
/// own, in the order the events happened, and never while the repository is locked. Each is only told an event that is
/// still true when its turn comes, as time has passed, and a listener before it may have changed things. Nor is one let
/// go while anything is locked: it may be all that holds something of the application's, whose deinit can do anything.
internal final class Listeners<Event> {
  private let lock = NSLock()
  private let queue: DispatchQueue
  private var listeners: [(id: Int, call: (Event) -> Void)] = []
  private var nextId = 0

  init(_ queue: DispatchQueue) {
    self.queue = queue
  }

  /// `current` are events which have already happened that this listener should be told about
  func add(_ listener: @escaping (Event) -> Void, current: [Event] = [], while stillTrue: @escaping () -> Bool = { true }) -> FeatureHubListener {
    let id: Int = lock.synchronized {
      nextId += 1
      listeners.append((nextId, listener))
      return nextId
    }
    if !current.isEmpty {
      queue.async {
        for event in current where stillTrue() { listener(event) }
      }
    }

    return FeatureHubListener { [weak self] in
      guard let self = self else {
        return
      }
      // returned so that it is let go once this is unlocked
      _ = self.lock.synchronized { self.listeners.firstIndex { $0.id == id }.map { self.listeners.remove(at: $0) } }
    }
  }

  func send(_ event: Event, while stillTrue: @escaping () -> Bool = { true }) {
    // those who are listening now, one added later is told what has happened when it is added
    let ids = lock.synchronized { listeners.map { $0.id } }
    if !ids.isEmpty {
      queue.async {
        // only looked up now, as whoever sent this has the repository locked and mustn't be the last to hold one
        for id in ids where stillTrue() { self.listener(id)?(event) }
      }
    }
  }

  private func listener(_ id: Int) -> ((Event) -> Void)? {
    lock.synchronized { listeners.first { $0.id == id }?.call }
  }
}
