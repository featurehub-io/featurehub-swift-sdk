import Foundation
import Logging

var logger = Logger(label: "io.featurehub")

extension NSLocking {
  /// runs the block while holding the lock. It is synchronous, so the lock is never held across an await.
  func synchronized<T>(_ block: () throws -> T) rethrows -> T {
    lock()
    defer { unlock() }
    return try block()
  }
}

/// Something to wait for that happens once, or not at all
@_spi(FeatureHub) public final class OneShot: @unchecked Sendable {
  private let lock = NSLock()
  private var fired = false
  private var waiting: CheckedContinuation<Void, Never>?

  public init() {
  }

  public func fire() {
    let waiter: CheckedContinuation<Void, Never>? = lock.synchronized {
      fired = true
      defer { waiting = nil }
      return waiting
    }
    waiter?.resume()
  }

  /// only one task can wait. Without a timeout it has to be certain to be fired.
  public func wait(_ timeout: TimeInterval? = nil) async {
    await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
      let alreadyFired: Bool = lock.synchronized {
        if !fired {
          waiting = continuation
        }
        return fired
      }
      if alreadyFired {
        continuation.resume()
      } else if let timeout = timeout {
        DispatchQueue.global().asyncAfter(deadline: .now() + timeout) { self.fire() }
      }
    }
  }
}
