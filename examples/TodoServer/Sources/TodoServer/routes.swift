import Vapor
@preconcurrency import featurehub_swift_sdk

func routes(_ app: Application, featureHub: EdgeFeatureHubConfig) throws {
    let store = TodoStore()

    app.get { req async in
        "It works!"
    }

    app.get("hello") { req async -> String in
        "Hello, world!"
    }

    app.get("health", "liveness") { _ in
        "ok"
    }

    // ready once there are features. They can still be used if the connection has gone since, so stalled is too
    app.get("health", "readiness") { _ -> String in
        switch featureHub.repository.readiness {
        case .ready, .stalled: return "ok"
        case .notReady, .failed: throw Abort(.serviceUnavailable, reason: "there are no features yet")
        }
    }

    /// the user's todos, with their titles processed for the user
    @Sendable func list(_ req: Request, _ user: String) async throws -> [Todo] {
        let context = try await req.featureHub.user(user).build()
        return await store.list(user).map {
            Todo(id: $0.id, title: processTitle($0.title, context), resolved: $0.resolved)
        }
    }

    let todos = app.grouped("todo", ":user")

    todos.get { req async throws -> [Todo] in
        try await list(req, try req.parameters.require("user"))
    }

    todos.post { req async throws -> [Todo] in
        let user = try req.parameters.require("user")
        await store.add(try req.content.decode(Todo.self), for: user)
        return try await list(req, user)
    }

    todos.delete { req async throws -> HTTPStatus in
        await store.removeAll(for: try req.parameters.require("user"))
        return .noContent
    }

    todos.put(":id", "resolve") { req async throws -> [Todo] in
        let user = try req.parameters.require("user")
        guard await store.resolve(try req.parameters.require("id"), for: user) else {
            throw Abort(.notFound)
        }
        return try await list(req, user)
    }

    todos.delete(":id") { req async throws -> [Todo] in
        let user = try req.parameters.require("user")
        await store.remove(try req.parameters.require("id"), for: user)
        return try await list(req, user)
    }
}
