import Foundation
import Network
import XCTest

/// A real HTTP server, so that what goes over the wire is tested rather than what we meant to send
final class TestServer {
  struct Request {
    let method: String
    /// the path and query, exactly as they were sent
    let target: String
    /// the names are in lowercase
    let headers: [String: String]
    let body: Data
    let at = Date()
  }

  /// the server's end of a request
  final class Exchange {
    fileprivate let connection: NWConnection

    fileprivate init(_ connection: NWConnection) {
      self.connection = connection
    }

    func send(_ text: String) {
      connection.send(content: Data(text.utf8), completion: .contentProcessed { _ in })
    }

    func close() {
      connection.send(content: nil, contentContext: .finalMessage, isComplete: true, completion: .contentProcessed { [connection] _ in
        connection.cancel()
      })
    }

    /// told when the other end has gone, which it can only be once it has sent its request
    func whenDropped(_ block: @escaping () -> Void) {
      connection.receive(minimumIncompleteLength: 1, maximumLength: 1) { _, _, _, _ in block() }
    }

    func respond(_ status: Int, _ body: String = "", _ headers: [String: String] = [:]) {
      let all = ["Content-Type": "application/json", "Content-Length": "\(body.utf8.count)", "Connection": "close"]
        .merging(headers) { $1 }
      send("HTTP/1.1 \(status) Status\r\n" + all.map { "\($0.key): \($0.value)\r\n" }.joined() + "\r\n" + body)
      close()
    }

    /// starts a stream, which lasts until it is closed
    func stream(_ headers: [String: String] = ["Content-Type": "text/event-stream"]) {
      send("HTTP/1.1 200 OK\r\nConnection: close\r\n" + headers.map { "\($0.key): \($0.value)\r\n" }.joined() + "\r\n")
    }

    func event(_ name: String, _ data: String? = nil, id: String? = nil) {
      send("event: \(name)\n" + (data.map { "data: \($0)\n" } ?? "") + (id.map { "id: \($0)\n" } ?? "") + "\n")
    }
  }

  private let listener: NWListener
  private let queue = DispatchQueue(label: "test-server")
  private let lock = NSLock()
  private var received: [Request] = []
  /// given the request, and how many there were before it
  private let handler: (Request, Int, Exchange) -> Void

  init(_ handler: @escaping (Request, Int, Exchange) -> Void) throws {
    self.handler = handler
    // only here, as another program can have the same port on this address if ours is for all of them
    let parameters = NWParameters.tcp
    parameters.requiredLocalEndpoint = .hostPort(host: "127.0.0.1", port: .any)
    listener = try NWListener(using: parameters)
    let started = DispatchSemaphore(value: 0)
    listener.stateUpdateHandler = { if $0 == .ready { started.signal() } }
    listener.newConnectionHandler = { [weak self] connection in
      guard let self = self else { return connection.cancel() }
      connection.start(queue: self.queue)
      self.read(connection, Data())
    }
    listener.start(queue: queue)
    XCTAssertEqual(started.wait(timeout: .now() + 5), .success)
  }

  deinit {
    listener.cancel()
  }

  var url: String {
    "http://127.0.0.1:\(listener.port!.rawValue)"
  }

  var requests: [Request] {
    lock.lock()
    defer { lock.unlock() }
    return received
  }

  private func read(_ connection: NWConnection, _ sofar: Data) {
    connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { data, _, _, error in
      guard let data = data, error == nil else { return connection.cancel() }
      let all = sofar + data
      guard let end = all.range(of: Data("\r\n\r\n".utf8)) else { return self.read(connection, all) }

      let lines = String(decoding: all[..<end.lowerBound], as: UTF8.self).components(separatedBy: "\r\n")
      let first = lines[0].components(separatedBy: " ")
      var headers: [String: String] = [:]
      for line in lines.dropFirst() {
        let colon = line.firstIndex(of: ":")!
        headers[line[..<colon].lowercased()] = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
      }
      let body = all[end.upperBound...]
      if body.count < Int(headers["content-length"] ?? "0")! { return self.read(connection, all) }

      let request = Request(method: first[0], target: first[1], headers: headers, body: Data(body))
      self.lock.lock()
      let count = self.received.count
      self.received.append(request)
      self.lock.unlock()
      self.handler(request, count, Exchange(connection))
    }
  }
}

/// the JSON FeatureHub sends for a feature
func feature(_ key: String, _ value: String, version: Int = 1, type: String = "STRING", extra: String = "") -> String {
  #"{"id":"\#(key)-id","key":"\#(key)","l":false,"version":\#(version),"type":"\#(type)","value":\#(value)\#(extra)}"#
}

func environment(_ features: String..., pollInterval: String? = nil) -> String {
  #"{"id":"e1","features":[\#(features.joined(separator: ","))]\#(pollInterval.map { #","pollInterval":\#($0)"# } ?? "")}"#
}

/// events in the order they were told to a listener
final class Recorder<T> {
  private let lock = NSLock()
  private var all: [T] = []

  func add(_ value: T) {
    lock.lock()
    all.append(value)
    lock.unlock()
  }

  var values: [T] {
    lock.lock()
    defer { lock.unlock() }
    return all
  }
}

func waitUntil(_ seconds: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line, _ condition: () -> Bool) async {
  let end = Date() + seconds
  while Date() < end {
    if condition() { return }
    try? await Task.sleep(nanoseconds: 5_000_000)
  }
  XCTFail("gave up waiting", file: file, line: line)
}

func pause(_ seconds: TimeInterval) async {
  try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
}
