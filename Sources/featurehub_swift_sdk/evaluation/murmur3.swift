import Foundation

/// MurmurHash3 (x86, 32-bit) of the UTF-8 bytes of `key`. Every FeatureHub SDK must give the same
/// result, or a user would be in a different rollout bucket on each platform.
internal func murmur3(_ key: String, seed: UInt32 = 0) -> UInt32 {
  let bytes = Array(key.utf8)
  let c1: UInt32 = 0xcc9e2d51
  let c2: UInt32 = 0x1b873593

  func mix(_ k: UInt32) -> UInt32 {
    let m = k &* c1
    return ((m << 15) | (m >> 17)) &* c2
  }

  var hash = seed
  let blocks = bytes.count / 4

  for block in 0..<blocks {
    let i = block * 4
    let k = UInt32(bytes[i]) | UInt32(bytes[i + 1]) << 8 | UInt32(bytes[i + 2]) << 16 | UInt32(bytes[i + 3]) << 24
    hash ^= mix(k)
    hash = (hash << 13) | (hash >> 19)
    hash = hash &* 5 &+ 0xe6546b64
  }

  var tail: UInt32 = 0
  for i in stride(from: bytes.count - 1, through: blocks * 4, by: -1) {
    tail = tail << 8 | UInt32(bytes[i])
  }
  if bytes.count % 4 != 0 {
    hash ^= mix(tail)
  }

  hash ^= UInt32(truncatingIfNeeded: bytes.count)
  hash ^= hash >> 16
  hash = hash &* 0x85ebca6b
  hash ^= hash >> 13
  hash = hash &* 0xc2b2ae35
  hash ^= hash >> 16
  return hash
}

/// where a percentage key falls for a feature: 0 to 999,999 (a percentage with four decimal places)
internal func rolloutPercentage(key: String, featureId: String) -> Int {
  Int((Double(murmur3(key + featureId)) / 4294967296 * 1_000_000).rounded(.down))
}
