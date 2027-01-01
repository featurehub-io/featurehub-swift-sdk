import Foundation
import Logging
import XCTest
@testable @_spi(FeatureHub) import featurehub_swift_sdk

/// A URL can have a password, an API key or the user's context in it, so nothing that might quote one is logged
final class LogTests: XCTestCase {
  private struct Recording: LogHandler {
    let lines: Recorder<String>
    var metadata: Logger.Metadata = [:]
    var logLevel = Logger.Level.trace
    subscript(metadataKey key: String) -> Logger.Metadata.Value? {
      get { metadata[key] }
      set { metadata[key] = newValue }
    }
    func log(level: Logger.Level, message: Logger.Message, metadata: Logger.Metadata?, source: String, file: String, function: String, line: UInt) {
      lines.add("\(level) \(message) \(metadata ?? [:])")
    }
  }

  private let original = logger
  private let lines = Recorder<String>()

  override func setUp() {
    logger = Logger(label: "ling") { [lines] _ in Recording(lines: lines) }
    logger.logLevel = .trace
  }

  override func tearDown() {
    logger = original
  }

  private let secrets = ["kwongpastry", "keepsilent", "alwayswonder", "omuco"]

  private func check(_ what: String, file: StaticString = #filePath, line: UInt = #line) {
    XCTAssertFalse(lines.values.isEmpty, what, file: file, line: line)
    for logged in lines.values where secrets.contains(where: { logged.lowercased().contains($0) }) {
      XCTFail("\(what): \(logged)", file: file, line: line)
    }
  }

  private let url = "http://ling:kwongpastry@omu.example.com/features/default/uni/alwayswonder?token=keepsilent&xfeaturehub=plan%3Domuco"

  private var damaged: [String] {
    let fields = [("id", "\"1\""), ("key", "\"orm\""), ("version", "1"), ("type", "\"STRING\""), ("value", "\"tofu\""), ("l", "false")]
    var bodies = [url, "[\"\(url)\"]", "{\"\(url)\":1}"]
    for bad in fields.map({ $0.0 }) {
      for missing in [nil] + fields.map({ $0.0 }) {
        let feature = fields.filter { $0.0 != missing }.map { "\"\($0.0)\":\($0.0 == bad ? "\"\(url)\"" : $0.1)" }.joined(separator: ",")
        bodies.append("[{\(feature)}]")
      }
    }
    return bodies
  }

  func testNothingSecretIsLogged() async throws {
    for mode in ["polling", "streaming", "snapshot"] {
      let answers: [(String, (TestServer.Exchange) -> Void)] = damaged.map { body in
        ("200 \(body)", { exchange in
          if mode == "streaming" {
            exchange.stream()
            exchange.event("features", body)
            exchange.event("feature", String(body.dropFirst().dropLast()))
            exchange.event("delete_feature", String(body.dropFirst().dropLast()))
          } else {
            exchange.respond(200, mode == "snapshot" ? body : "[{\"id\":\"e\",\"features\":\(body)}]")
          }
        })
      } + [403, 503].map { status in
        ("\(status)", { [url] in $0.respond(status, url, ["Content-Type": url]) })
      } + [("content type", { [url] in $0.respond(200, "[]", ["Content-Type": url]) })]

      let server = try TestServer { _, count, exchange in answers[count].1(exchange) }
      let host = server.url.replacingOccurrences(of: "://", with: "://ling:kwongpastry@") + "?token=keepsilent"
      for answer in answers {
        try await ask(host, mode)
        check("\(mode) \(answer.0)")
      }
      // there is nothing there, and it can't be a URL
      try await ask("http://ling:kwongpastry@127.0.0.1:1?token=keepsilent", mode)
      if mode != "snapshot" {
        try await ask("http://ling:kwongpastry@[omu?token=keepsilent", mode)
      }
      check(mode)
    }
    XCTAssertTrue(lines.values.contains { $0.contains("503") })
    XCTAssertTrue(lines.values.contains { $0.contains("URLError") })
  }

  private func ask(_ host: String, _ mode: String, until heard: (() -> Bool)? = nil) async throws {
    let config: EdgeFeatureHubConfig
    if mode == "snapshot" {
      config = try EdgeFeatureHubConfig(featuresUrl: host)
    } else {
      config = try EdgeFeatureHubConfig(host, ["default/uni/alwayswonder"])
      if mode == "streaming" { try config.streaming() }
    }
    let context = config.newContext().user("ling").attribute("plan", "omuco")
    let building = Task { try await context.build() }
    // a stream that has sent nothing we can use is still open
    if mode == "streaming" {
      if let heard = heard { await waitUntil { heard() } } else { await pause(0.05) }
      config.close()
    }
    try await building.value
    _ = context.feature(url)
    config.close()
  }

  func testAHostThatIsNotAURLIsNotRepeated() async throws {
    // which are a bad host name, no http:// with and without a password, a password that is read as the port or
    // the path, and slashes that are missing
    let hosts = ["http://ling:kwongpastry@[omu", "omu.example.com", "ling:kwongpastry@omu.example.com", "http://ling:kwongpastry/uni",
                 "ling:kwongpastry/uni", "ling:kwongpastry",
                 "http:/ling:kwongpastry@omu.example.com", "http:ling:kwongpastry@omu.example.com", "kwongpastry%40omu.example.com",
                 "kwongpastry%2Funi", "kwongpastry%C3%A9",
                 "http://kwongpastry%40omu.example.com/", "http://kwongpastry%2Funi/", "http://kwongpastry%C3%A9/", "http://kwongpastry%25/"].map { $0 + "?token=keepsilent" }
    // these are URLs, of a server called ling or kwongpastry
    let urls = ["http://ling:1/kwongpastry@omu.example.com?token=keepsilent", "http://ling:1/kwongpastry%40omu.example.com?token=keepsilent",
                "http://ling:1/kwongpastry?keepsilent@omu.example.com", "http://ling:1/kwongpastry#keepsilent@omu.example.com",
                "ling://kwongpastry/uni?token=keepsilent", "//kwongpastry/uni?token=keepsilent"]
    for host in hosts + urls {
      var said: [String] = []
      func write(_ value: Any) {
        var text = ""
        dump(value, to: &text)
        said += ["\(value)", String(reflecting: value), text]
      }

      if urls.contains(host) {
        try await ask(host, "snapshot")
        check("snapshot \(host)")
      } else {
        XCTAssertThrowsError(try EdgeFeatureHubConfig(featuresUrl: host), host) {
          write($0)
          write($0 as NSError)
          said.append($0.localizedDescription)
        }
      }
      let result = await FeatureUpdater(host, "default/uni/alwayswonder").setLock("orm", true)
      XCTAssertFalse(result.success, host)
      write(result)
      for text in said {
        XCTAssertFalse(secrets.contains { text.lowercased().contains($0) }, text)
      }
      for mode in ["polling", "streaming"] {
        let before = lines.values.count
        // that it failed is said, without saying where
        let failed = { self.lines.values.dropFirst(before).contains { $0.contains("valid URL") || $0.contains("URLError") } }
        try await ask(host, mode, until: failed)
        XCTAssertTrue(failed(), "\(mode) \(host)")
        check("\(mode) \(host)")
      }
    }
  }

  func testARefusedUserAndABrokenStoreSayNothingSecret() async throws {
    struct Broken: Error { let address: String }
    final class Store: FeatureStore {
      func attach(_ target: FeatureStoreTarget) throws { throw Broken(address: "redis://ling:kwongpastry@omu") }
      func close() {}
    }
    let server = try TestServer { _, _, exchange in exchange.respond(200, "[]") }
    let config = try EdgeFeatureHubConfig(server.url, ["default/uni/ling"]).featureStore(Store())
    try await config.newContext().user("keepsilent").build()
    do {
      try await config.newContext().user("alwayswonder").build()
      XCTFail("it wasn't refused")
    } catch {
      for text in ["\(error)", error.localizedDescription, String(reflecting: error)] {
        XCTAssertFalse(secrets.contains { text.lowercased().contains($0) }, text)
      }
      XCTAssertTrue(error.localizedDescription.contains("create a new one for the other user"))
    }
    // which has nobody to throw it to
    _ = config.newContext().user("alwayswonder")
    _ = config.start()
    await waitUntil { lines.values.contains { $0.contains("the context hasn't been changed") } }
    check("refused")
    config.close()
  }

  func testAnApplicationsOwnErrorsAreNotRepeated() async throws {
    // a " in a URL's query doesn't end it, and an error can have more after it
    struct Failed: Error, CustomStringConvertible, LocalizedError {
      let description = #"couldn't send to http://ling:kwongpastry@omu.example.com/?shop="omu"&token=keepsilent"#
      var errorDescription: String? { description }
    }
    struct Plugin: UsagePlugin {
      func send(_ event: UsageEvent) throws { throw Failed() }
    }
    final class Store: FeatureStore {
      func attach(_ target: FeatureStoreTarget) throws { throw Failed() }
      func close() {}
    }
    let config = try EdgeFeatureHubConfig("http://localhost", ["default/uni/ling*orm"]).featureStore(Store()).usagePlugin(Plugin())
    config.recordUsage("fwend", attributes: EvaluationAttributes(), params: [:])
    // what failed is said, and the kind of error it was
    XCTAssertEqual(lines.values.filter { $0.contains("Failed") }.count, 2, "\(lines.values)")
    XCTAssertTrue(lines.values.contains { $0.contains("fwend") })
    check("an application's errors")
    config.close()
  }
}
