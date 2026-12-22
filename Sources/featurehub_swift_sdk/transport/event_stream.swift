import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

internal struct ServerSentEvent: Equatable {
  let name: String
  let data: String
}

/// Turns the bytes of a text/event-stream into events, however they are split up when they arrive
internal struct EventStreamParser {
  private var line: [UInt8] = []
  private var lastWasReturn = false
  private var firstLine = true
  private var name = ""
  private var data: [String] = []
  private var pendingId: String?

  /// the id of the last event, which is asked for when reconnecting
  private(set) var lastEventId: String?
  /// how long the server would like us to wait before reconnecting, in seconds
  private(set) var retry: TimeInterval?

  init(lastEventId: String? = nil) {
    self.lastEventId = lastEventId
  }

  /// the next connection will be sent everything
  mutating func forgetLastEventId() {
    lastEventId = nil
  }

  mutating func feed<Bytes: Sequence>(_ bytes: Bytes, _ onEvent: (inout EventStreamParser, ServerSentEvent) -> Void) where Bytes.Element == UInt8 {
    for byte in bytes {
      // a line ends with \n, \r or \r\n
      let afterReturn = lastWasReturn
      lastWasReturn = byte == UInt8(ascii: "\r")
      if byte == UInt8(ascii: "\n") && afterReturn {
        continue
      }
      if byte != UInt8(ascii: "\n") && byte != UInt8(ascii: "\r") {
        line.append(byte)
        continue
      }

      if let event = endLine() {
        onEvent(&self, event)
      }
    }
  }

  private mutating func endLine() -> ServerSentEvent? {
    var bytes = line[...]
    if firstLine && bytes.starts(with: [0xef, 0xbb, 0xbf]) {
      bytes = bytes.dropFirst(3)
    }
    firstLine = false
    let text = String(decoding: bytes, as: UTF8.self)
    line.removeAll(keepingCapacity: true)

    if text.isEmpty {
      return endEvent()
    }

    let colon = text.firstIndex(of: ":")
    var value = colon.map { text[text.index(after: $0)...] } ?? ""
    if value.hasPrefix(" ") {
      value = value.dropFirst()
    }

    switch text[..<(colon ?? text.endIndex)] {
    case "event": name = String(value)
    case "data": data.append(String(value))
    case "id" where !value.contains("\0"): pendingId = String(value)
    case "retry":
      if !value.isEmpty, value.utf8.allSatisfy({ (UInt8(ascii: "0")...UInt8(ascii: "9")).contains($0) }), let ms = Double(value) {
        retry = ms / 1000
      }
    default: break // a comment (which starts with the colon), or something we don't know
    }
    return nil
  }

  private mutating func endEvent() -> ServerSentEvent? {
    defer {
      name = ""
      data = []
      pendingId = nil
    }
    // an event without an id leaves it as it was
    if let id = pendingId {
      lastEventId = id.isEmpty ? nil : id
    }
    if name.isEmpty && data.isEmpty {
      return nil
    }
    return ServerSentEvent(name: name.isEmpty ? "message" : name, data: data.joined(separator: "\n"))
  }
}

/// One connection to an event stream. Everything is called on the queue it is given.
internal final class EventStreamConnection: NSObject, URLSessionDataDelegate {
  enum End {
    /// the response wasn't a stream
    case status(Int)
    /// it was a stream, or something said it was, but it has gone
    case dropped(String)
  }

  private let onData: (Data) -> Void
  private let onEnd: (End) -> Void
  private var session: URLSession?
  private var ended = false

  init(_ request: URLRequest, configuration: URLSessionConfiguration, readTimeout: TimeInterval, queue: DispatchQueue,
       onData: @escaping (Data) -> Void, onEnd: @escaping (End) -> Void) {
    self.onData = onData
    self.onEnd = onEnd
    super.init()

    let operations = OperationQueue()
    operations.underlyingQueue = queue
    operations.maxConcurrentOperationCount = 1

    var request = request
    // this is how long there can be nothing at all, not how long the stream can last
    request.timeoutInterval = readTimeout
    let session = URLSession(configuration: configuration, delegate: self, delegateQueue: operations)
    self.session = session
    session.dataTask(with: request).resume()
  }

  /// nothing is called after this
  func cancel() {
    ended = true
    session?.invalidateAndCancel()
    session = nil
  }

  private func end(_ reason: End) {
    if ended {
      return
    }
    cancel()
    onEnd(reason)
  }

  func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                  completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
    let http = response as? HTTPURLResponse
    guard let status = http?.statusCode, status == 200 else {
      completionHandler(.cancel)
      return end(.status(http?.statusCode ?? 0))
    }

    // a login page from a wifi hotspot, for example
    if let type = http?.value(forHTTPHeaderField: "Content-Type"), !type.lowercased().hasPrefix("text/event-stream") {
      completionHandler(.cancel)
      return end(.dropped("the response was \(type) and not an event stream"))
    }
    completionHandler(.allow)
  }

  func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
    if !ended {
      onData(data)
    }
  }

  func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
    end(.dropped(error?.localizedDescription ?? "the stream ended"))
  }
}
