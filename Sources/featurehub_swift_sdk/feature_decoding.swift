import Foundation

internal extension UUID {
  /// the id if it is a UUID, otherwise one that is always the same for that id
  init(featureHubId id: String) {
    if let uuid = UUID(uuidString: id) {
      self = uuid
      return
    }

    let hex = Array(sha256(id).prefix(32))
    let groups = [0..<8, 8..<12, 12..<16, 16..<20, 20..<32].map { String(hex[$0]) }
    self = UUID(uuidString: groups.joined(separator: "-"))!
  }
}

/// one feature of a list, nil if it isn't one we can use
internal struct LenientFeatureState: Decodable {
  let feature: FeatureState?

  init(from decoder: Decoder) throws {
    do {
      let state = try FeatureState(from: decoder)
      if state.isValid {
        feature = state
        return
      }
      logger.warning("ignoring feature \(state.key), it has no version or type")
    } catch {
      logger.warning("ignoring an invalid feature: \(error)")
    }
    feature = nil
  }
}

/// a feature that has been deleted, which doesn't need to have anything but its key
internal struct DeletedFeature: Decodable {
  let state: FeatureState

  private enum CodingKeys: CodingKey {
    case id, key
  }

  init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    let key = try container.decode(String.self, forKey: .key)
    if let id = try container.decodeIfPresent(String.self, forKey: .id) {
      state = FeatureState(featureId: id, key: key)
    } else {
      state = FeatureState(id: UUID(), key: key)
    }
  }
}

internal extension FeatureState {
  /// a feature needs its version to know which is newer, and its type to know what its value is
  var isValid: Bool {
    version != nil && type != nil
  }
}

/// a list whose entries may be null
internal func decodeEnvironments(_ body: Data) throws -> [FeatureEnvironmentCollection] {
  try JSONDecoder().decode([FeatureEnvironmentCollection?].self, from: body).compactMap { $0 }
}
