//
// How a context change is handed from the context to the edge while other requests are going on.
//

import Foundation
import XCTest
@testable @_spi(FeatureHub) import featurehub_swift_sdk
import Quick
import Nimble

// an edge whose context changes take a while, so a build can still be waiting on one
private final class SlowEdge: EdgeService {
  private let lock = NSLock()
  private var _started = 0
  private var _finished = 0

  var started: Int { lock.synchronized { _started } }
  var finished: Int { lock.synchronized { _finished } }

  func poll() async {
  }

  func context_change(_ new_header: String) async {
    lock.synchronized { _started += 1 }
    try? await Task.sleep(nanoseconds: 200_000_000)
    lock.synchronized { _finished += 1 }
  }

  func close() {
  }
}

final class ContextChangeTests: QuickSpec {
  override func spec() {
    var repo: Repository!
    var requestor: ScriptedRequestor!
    var edge: UseBasedEdge!

    beforeEach {
      repo = Repository()
      requestor = ScriptedRequestor()
      edge = UseBasedEdge(repo, try! EdgeFeatureHubConfig("http://localhost", ["123/abc"]), 30, requestor: requestor)
    }

    describe("building a context") {
      it("waits for an earlier build of the same context to reach the edge") {
        let slowEdge = SlowEdge()
        let ctx = ServerEvalFeatureContext(Repository(), slowEdge)
        ctx.user("ling").attribute("plan", "a")

        let first = Task { try! await ctx.build() } // like the build start() kicks off
        await eventually { slowEdge.started == 1 }

        try! await ctx.build()
        expect(slowEdge.started) == 1
        expect(slowEdge.finished) == 1

        await first.value
      }

      it("doesn't report ready until the new context's features have arrived") {
        let ctx = ServerEvalFeatureContext(repo, edge)
        requestor.respond = { call in
          call.header == "plan=b,userkey=ling" ? ScriptedRequestor.features("for-b") : ScriptedRequestor.features("for-old-context")
        }

        // a poll for the old context is in flight when the context changes
        requestor.hold = true
        let inflight = Task { await edge.poll() }
        await eventually { requestor.waiting == 1 }

        requestor.hold = false
        ctx.user("ling").attribute("plan", "b")
        try! await ctx.build()
        expect(repo.readiness) == .ready
        expect(repo.feature("for-b").exists) == true

        // the old context's answer arrives late and is ignored
        requestor.release()
        await inflight.value
        expect(repo.feature("for-old-context").exists) == false
      }
    }

    describe("a context change queued with the edge") {
      it("means a response already in flight for the old context is ignored") {
        requestor.respond = { _ in ScriptedRequestor.features("for-old-context") }
        requestor.hold = true
        let inflight = Task { await edge.poll() }
        await eventually { requestor.waiting == 1 }

        edge.contextChangeQueued()
        requestor.release()
        await inflight.value

        expect(repo.readiness) == .notReady
        expect(repo.feature("for-old-context").exists) == false
      }

      it("holds back other polls until it arrives, and then makes the request itself") {
        requestor.respond = { _ in ScriptedRequestor.features("f") }
        edge.contextChangeQueued()

        await edge.poll() // e.g. from a feature being used
        expect(requestor.calls.count) == 0

        await edge.context_change("plan=b,userkey=ling")
        expect(requestor.calls.map { $0.header }) == ["plan=b,userkey=ling"]
        expect(repo.readiness) == .ready
      }

      it("only makes the request for the newest of several changes") {
        requestor.respond = { _ in ScriptedRequestor.features("f") }
        edge.contextChangeQueued()
        edge.contextChangeQueued()

        await edge.context_change("plan=b,userkey=ling")
        await edge.context_change("plan=c,userkey=ling")
        expect(requestor.calls.map { $0.header }) == ["plan=c,userkey=ling"]
      }

      it("still makes a request when the header is the one the edge already has") {
        requestor.respond = { _ in ScriptedRequestor.features("f", etag: "etag-for-a") }
        await edge.context_change("plan=a,userkey=ling")

        // a poll for the same context is in flight when the change is queued, so its answer is discarded
        edge.ensureCacheExpired()
        requestor.hold = true
        let inflight = Task { await edge.poll() }
        await eventually { requestor.waiting == 1 }

        edge.contextChangeQueued()
        repo.contextChanging()
        requestor.release()
        await inflight.value
        expect(repo.readiness) == .stalled

        requestor.hold = false
        await edge.context_change("plan=a,userkey=ling")
        expect(requestor.calls.count) == 3
        // without the etag, so we get the features back rather than a 304
        expect(requestor.calls.last?.etag).to(beNil())
        expect(repo.readiness) == .ready
      }
    }

    describe("a server evaluated context") {
      it("no longer has the features the previous context had that the new one doesn't") {
        let ctx = ServerEvalFeatureContext(repo, edge)
        requestor.respond = { call in
          call.header == "plan=a,userkey=ling" ? ScriptedRequestor.features("x", "y") : ScriptedRequestor.features("y")
        }

        ctx.user("ling").attribute("plan", "a")
        try! await ctx.build()
        expect(ctx.feature("x").enabled) == true

        ctx.user("ling").attribute("plan", "b")
        try! await ctx.build()
        expect(ctx.feature("x").exists) == false
        expect(ctx.feature("x").enabled) == false
        expect(ctx.feature("y").enabled) == true
      }
    }

    describe("a context change") {
      it("isn't held up by a poll that starts while it is being made") {
        requestor.respond = { _ in ScriptedRequestor.features("f") }
        requestor.hold = true
        let change = Task { await edge.context_change("plan=b,userkey=ling") }
        await eventually { requestor.waiting == 1 }

        await edge.poll() // the request is already the context change's, so this does nothing
        expect(requestor.calls.count) == 1

        requestor.release()
        await change.value
        expect(repo.readiness) == .ready
      }

      it("doesn't send the old context's etag") {
        requestor.respond = { _ in ScriptedRequestor.features("f", etag: "etag-for-a") }
        await edge.context_change("plan=a,userkey=ling")
        expect(edge.etag) == "etag-for-a"

        await edge.context_change("plan=b,userkey=ling")
        expect(requestor.calls.last?.header) == "plan=b,userkey=ling"
        expect(requestor.calls.last?.etag).to(beNil())
      }

      it("still sends the etag when polling the same context again") {
        requestor.respond = { _ in ScriptedRequestor.features("f", etag: "etag-for-a") }
        await edge.context_change("plan=a,userkey=ling")

        edge.ensureCacheExpired()
        await edge.poll()
        expect(requestor.calls.last?.etag) == "etag-for-a"
      }
    }
  }
}

final class ContextLabelTests: XCTestCase {
  // an edge whose response for the old context arrives just as the next change is made
  private final class LastMoment: EdgeService, ContextChangeAware {
    let repo: Repository
    var onQueued: (() -> Void)?
    init(_ repo: Repository) { self.repo = repo }
    func contextChangeQueued() { onQueued?() }
    func poll() async {}
    func context_change(_ newHeader: String) async {}
    func close() {}
  }

  func testFeaturesThatArriveAsTheContextChangesAreTheOldContexts() async throws {
    let repo = Repository()
    func who(_ plan: String) -> FeatureState { FeatureState(featureId: "1", key: "who", version: 1, type: .string, value: .init(plan)) }
    let edge = LastMoment(repo)
    let context = ServerEvalFeatureContext(repo, edge)
    context.user("ling").attribute("plan", "always-wonder")
    _ = try context.queueContextChange()
    repo.updateFeatures([who("always-wonder")])
    context.user("ling").attribute("plan", "keep-silent")
    _ = try context.queueContextChange()
    XCTAssertEqual(context.held("who", repo).header, "plan=always-wonder,userkey=ling")

    edge.onQueued = { repo.updateFeatures([who("keep-silent")]) }
    context.user("ling").attribute("plan", "char-siu")
    _ = try context.queueContextChange()
    let held = context.held("who", repo)
    XCTAssertEqual(held.state?.value, "keep-silent")
    XCTAssertEqual(held.header, "plan=keep-silent,userkey=ling")
    XCTAssertEqual(held.readiness, .stalled)
  }
}
