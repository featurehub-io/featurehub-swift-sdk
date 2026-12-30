import Foundation
import Vapor

/// what is sent and received: featurehub-sdk-docs specs/todo-server-tests.yaml todo_api
struct Todo: Content {
    var id: String
    var title: String
    var resolved: Bool

    init(id: String, title: String, resolved: Bool = false) {
        self.id = id
        self.title = title
        self.resolved = resolved
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        title = try container.decode(String.self, forKey: .title)
        resolved = try container.decodeIfPresent(Bool.self, forKey: .resolved) ?? false
    }
}

/// each user's todos, as they were added
actor TodoStore {
    private var todos: [String: [Todo]] = [:]

    func list(_ user: String) -> [Todo] {
        todos[user] ?? []
    }

    func add(_ todo: Todo, for user: String) {
        todos[user, default: []].append(todo)
    }

    /// false if there is no such todo
    func resolve(_ id: String, for user: String) -> Bool {
        guard let index = todos[user]?.firstIndex(where: { $0.id == id }) else {
            return false
        }
        todos[user]?[index].resolved = true
        return true
    }

    func remove(_ id: String, for user: String) {
        todos[user]?.removeAll { $0.id == id }
    }

    func removeAll(for user: String) {
        todos[user] = nil
    }
}
