//
// The request the default requestor sends, and what the edge does with what comes back.
//

import Foundation
@testable import featurehub_swift_sdk
import Quick
import Nimble

final class RequestorTests: QuickSpec {
  override func spec() {
    describe("the request") {
      afterEach {
        OpenAPIClientAPI.customHeaders.removeAll()
      }

      func request(_ host: String, etag: String? = nil, header: String? = nil, headers: [String: String] = [:]) -> URLRequest {
        DefaultFeatureRequestor(host, options: HTTPOptions(headers: headers))
          .request(apiKeys: ["orm/k1*tofu", "k2"], contextSha: "abc", etag: etag, header: header)!
      }

      it("has its parameters in the order every sdk sends them, whether or not the url ends in a slash") {
        for url in ["http://edge.example.com", "http://edge.example.com/"] {
          expect(request(url).url?.absoluteString) ==
            "http://edge.example.com/features?apiKey=orm%2Fk1*tofu&apiKey=k2&contextSha=abc&sdk_version=2"
        }
      }

      it("keeps the host's own query first, without any parameter of ours") {
        expect(request("http://edge.example.com/?region=isaan&sdk_version=9&apiKey=x&b=a%26c").url?.absoluteString) ==
          "http://edge.example.com/features?region=isaan&b=a%26c&apiKey=orm%2Fk1*tofu&apiKey=k2&contextSha=abc&sdk_version=2"
      }

      it("sends its own etag and context, whatever the application's headers are") {
        OpenAPIClientAPI.customHeaders["x-featurehub"] = "userkey=someone-else"
        OpenAPIClientAPI.customHeaders["x-global"] = "chago"

        let mine = request("http://edge.example.com", etag: "1234", header: "userkey=ling",
          headers: ["IF-NONE-MATCH": "someone-elses-etag", "x-gateway": "fiona"])
        expect(mine.value(forHTTPHeaderField: "x-featurehub")) == "userkey=ling"
        expect(mine.value(forHTTPHeaderField: "if-none-match")) == "1234"
        expect(mine.value(forHTTPHeaderField: "x-gateway")) == "fiona"
        expect(mine.value(forHTTPHeaderField: "x-global")) == "chago"
      }

      it("sends no etag or context when there are none, even if the application's headers have them") {
        let mine = request("http://edge.example.com", headers: ["X-FeatureHub": "a=b", "If-None-Match": "x", "LAST-EVENT-ID": "y"])
        expect(mine.value(forHTTPHeaderField: "x-featurehub")).to(beNil())
        expect(mine.value(forHTTPHeaderField: "if-none-match")).to(beNil())
        expect(mine.value(forHTTPHeaderField: "last-event-id")).to(beNil())
      }
    }

    describe("the edge given a real response") {
      it("picks up the etag whatever case its name is in") {
        let requestor = ScriptedRequestor()
        let http = HTTPURLResponse(url: URL(string: "http://localhost/features/")!, statusCode: 200, httpVersion: "HTTP/1.1",
          headerFields: ["etag": "1234", "cache-control": "max-age=45"])!
        requestor.respond = { _ in Response(response: http, body: [FeatureEnvironmentCollection(id: UUID())], bodyData: nil) }
        let edge = UseBasedEdge(Repository(), try! EdgeFeatureHubConfig("http://localhost", ["123/abc"]), 30, requestor: requestor)

        await edge.poll()
        expect(edge.etag) == "1234"
        expect(edge.timeoutInSeconds) == 30
      }
    }

    describe("the edge given a failed request") {
      it("stops and tells the repository on a 404") {
        let repo = Repository()
        let requestor = ScriptedRequestor()
        requestor.respond = { _ in Response(statusCode: 404, header: [:], body: [], bodyData: nil) }
        let edge = UseBasedEdge(repo, try! EdgeFeatureHubConfig("http://localhost", ["123/abc"]), 30, requestor: requestor)

        await edge.poll()
        expect(repo.readiness) == .failed

        edge.ensureCacheExpired()
        await edge.poll()
        expect(requestor.calls.count) == 1
      }
    }
  }
}

// a requestor that records what it is asked for, answers with `respond` and, while `hold` is set,
// doesn't answer until `release()` is called
final class ScriptedRequestor: FeatureRequestor {
  struct Call {
    let contextSha: String?
    let etag: String?
    let header: String?
  }

  private let lock = NSLock()
  private var _calls: [Call] = []
  private var _hold = false
  private var _waiting: [CheckedContinuation<Void, Never>] = []
  private var _respond: (Call) -> Response<[FeatureEnvironmentCollection]>? = { _ in nil }

  var calls: [Call] { lock.synchronized { _calls } }
  var waiting: Int { lock.synchronized { _waiting.count } }

  var hold: Bool {
    get { lock.synchronized { _hold } }
    set { lock.synchronized { _hold = newValue } }
  }

  var respond: (Call) -> Response<[FeatureEnvironmentCollection]>? {
    get { lock.synchronized { _respond } }
    set { lock.synchronized { _respond = newValue } }
  }

  func release() {
    let waiting: [CheckedContinuation<Void, Never>] = lock.synchronized {
      let w = _waiting
      _waiting = []
      return w
    }

    waiting.forEach { $0.resume() }
  }

  func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>? {
    let call = Call(contextSha: contextSha, etag: etag, header: header)
    let hold: Bool = lock.synchronized {
      _calls.append(call)
      return _hold
    }

    if hold {
      await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
        lock.synchronized { _waiting.append(c) }
      }
    }

    return respond(call)
  }

  static func features(_ keys: String..., etag: String? = nil) -> Response<[FeatureEnvironmentCollection]> {
    Response(statusCode: 200, header: etag.map { ["etag": $0] } ?? [:],
      body: [FeatureEnvironmentCollection(id: UUID(), features: keys.map {
        FeatureState(id: UUID(), key: $0, l: false, version: 1, type: .boolean, value: true)
      })], bodyData: nil)
  }
}

// waits (briefly) for something another task is doing
func eventually(_ condition: () -> Bool) async {
  for _ in 0..<300 {
    if condition() {
      return
    }

    try? await Task.sleep(nanoseconds: 10_000_000)
  }
}
