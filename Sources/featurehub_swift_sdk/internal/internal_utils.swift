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

/// A feature's key as it can be logged. A damaged answer can have anything there, an address with an API key in it say.
internal func loggable(_ key: String) -> String {
  let valid = !key.isEmpty && key.utf8.allSatisfy {
    switch $0 {
    case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"), UInt8(ascii: "0")...UInt8(ascii: "9"),
         UInt8(ascii: "_"), UInt8(ascii: "."), UInt8(ascii: "-"): return true
    default: return false
    }
  }
  return valid ? key : "(whose key isn't valid)"
}

/// What sort of error it is, and nothing of what it says. That can quote the address, which has the API key or the
/// user's context in it, or whatever it was that couldn't be read.
internal func kind(of error: Error) -> String {
  if let error = error as? URLError {
    return "URLError \(error.code.rawValue)"
  }
  return "\(type(of: error))"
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
