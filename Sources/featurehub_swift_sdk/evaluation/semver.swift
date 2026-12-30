import Foundation

// SemVer 2.0.0 versions, and node-semver 7's ranges with their default options (not loose, and without
// includePrerelease): ^1.2, ~1.2, >=1.0.0 <2.0.0, 1.x || >=3.0.0, 1.2.3 - 2.3.4

/// A version, ordered by SemVer precedence. Build metadata takes no part in it, so isn't kept.
internal struct SemVer: Comparable {
  let major: Int
  let minor: Int
  let patch: Int
  let prerelease: [Substring]

  /// node-semver's Number.MAX_SAFE_INTEGER
  private static let largest = 9007199254740991

  init(_ major: Int, _ minor: Int, _ patch: Int, _ prerelease: [Substring] = []) {
    self.major = major
    self.minor = minor
    self.patch = patch
    self.prerelease = prerelease
  }

  /// `[v]MAJOR[.MINOR[.PATCH[-PRERELEASE][+BUILD]]]`, a missing part being 0. Nil for anything else.
  init?(_ text: String) {
    guard let partial = PartialVersion(text, strict: true), let major = partial.major else {
      return nil
    }
    self.init(major, partial.minor ?? 0, partial.patch ?? 0, partial.prerelease)
  }

  static func == (a: SemVer, b: SemVer) -> Bool {
    !(a < b) && !(b < a)
  }

  static func < (a: SemVer, b: SemVer) -> Bool {
    if a.major != b.major { return a.major < b.major }
    if a.minor != b.minor { return a.minor < b.minor }
    if a.patch != b.patch { return a.patch < b.patch }
    // a pre-release is lower than its release
    if a.prerelease.isEmpty || b.prerelease.isEmpty {
      return !a.prerelease.isEmpty && b.prerelease.isEmpty
    }

    for (x, y) in zip(a.prerelease, b.prerelease) where x != y {
      let (xIsNumber, yIsNumber) = (isNumber(x), isNumber(y))
      if xIsNumber && yIsNumber {
        // they have no leading zeros, so this is numeric order whatever their size
        return x.utf8.count != y.utf8.count ? x.utf8.count < y.utf8.count : x < y
      }
      if xIsNumber != yIsNumber {
        return xIsNumber
      }
      return x.utf8.lexicographicallyPrecedes(y.utf8)
    }
    return a.prerelease.count < b.prerelease.count
  }

  func sameRelease(as other: SemVer) -> Bool {
    major == other.major && minor == other.minor && patch == other.patch
  }

  static func isNumber(_ text: Substring) -> Bool {
    !text.isEmpty && text.utf8.allSatisfy { (UInt8(ascii: "0")...UInt8(ascii: "9")).contains($0) }
  }

  /// a number without leading zeros
  static func number(_ text: Substring) -> Int? {
    guard isNumber(text), text == "0" || !text.hasPrefix("0"), let value = Int(text), value <= largest else {
      return nil
    }
    return value
  }
}

/// A version whose parts may be missing or, in a range, a wildcard. A nil part is any version.
internal struct PartialVersion {
  var major: Int?
  var minor: Int?
  var patch: Int?
  var prerelease: [Substring] = []

  /// strict is a version rather than part of a range, so has no wildcards
  init?(_ text: String, strict: Bool) {
    guard text.utf8.count <= 256 else {
      return nil
    }

    var rest = Substring(text)
    if strict {
      if rest.hasPrefix("v") { rest = rest.dropFirst() }
    } else {
      rest = rest.drop(while: { $0 == "v" || $0 == "=" })
    }

    // the build is after the first +, and the pre-release after the first - before that
    var build: Substring?
    if let plus = rest.firstIndex(of: "+") {
      build = rest[rest.index(after: plus)...]
      rest = rest[..<plus]
    }
    var pre: Substring?
    if let dash = rest.firstIndex(of: "-") {
      pre = rest[rest.index(after: dash)...]
      rest = rest[..<dash]
    }

    let parts = rest.split(separator: ".", omittingEmptySubsequences: false)
    guard (1...3).contains(parts.count), parts.count == 3 || (pre == nil && (build == nil || !strict)) else {
      return nil
    }

    var numbers: [Int?] = []
    for part in parts {
      if !strict && (part == "x" || part == "X" || part == "*") {
        numbers.append(nil)
      } else if let number = SemVer.number(part) {
        numbers.append(number)
      } else {
        return nil
      }
    }

    if let build = build, PartialVersion.identifiers(build, leadingZeros: true) == nil {
      return nil
    }
    if let pre = pre {
      guard let identifiers = PartialVersion.identifiers(pre, leadingZeros: false) else {
        return nil
      }
      prerelease = identifiers
    }

    // anything after a wildcard is a wildcard too
    major = numbers[0]
    minor = major == nil || numbers.count < 2 ? nil : numbers[1]
    patch = minor == nil || numbers.count < 3 ? nil : numbers[2]
  }

  private static func identifiers(_ text: Substring, leadingZeros: Bool) -> [Substring]? {
    let parts = text.split(separator: ".", omittingEmptySubsequences: false)
    let valid = parts.allSatisfy { part in
      !part.isEmpty
        && part.utf8.allSatisfy { c in
          (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(c) || (UInt8(ascii: "a")...UInt8(ascii: "z")).contains(c)
            || (UInt8(ascii: "A")...UInt8(ascii: "Z")).contains(c) || c == UInt8(ascii: "-")
        }
        && (leadingZeros || !SemVer.isNumber(part) || part == "0" || !part.hasPrefix("0"))
    }
    return valid ? parts : nil
  }
}

internal struct SemVerRange {
  private enum Operator: String {
    case less = "<", lessOrEqual = "<=", greater = ">", greaterOrEqual = ">=", equal = "="
  }

  private struct Comparator {
    let op: Operator
    let version: SemVer

    func test(_ other: SemVer) -> Bool {
      switch op {
      case .less: return other < version
      case .lessOrEqual: return other <= version
      case .greater: return other > version
      case .greaterOrEqual: return other >= version
      case .equal: return other == version
      }
    }
  }

  // any of the sets, all of the comparators in it. An empty set is any version
  private let sets: [[Comparator]]

  /// nil if node-semver would not accept it as a range
  init?(_ text: String) {
    var sets: [[Comparator]] = []
    for alternative in text.components(separatedBy: "||") {
      guard let set = SemVerRange.parseSet(alternative) else {
        return nil
      }
      // every version is at least 0.0.0
      sets.append(set.filter { !($0.op == .greaterOrEqual && $0.version.prerelease.isEmpty && $0.version == SemVer(0, 0, 0)) })
    }
    // if one of them is any version then so is the whole range, and that doesn't ask for any pre-release
    self.sets = sets.contains { $0.isEmpty } ? [[]] : sets
  }

  func includes(_ version: SemVer) -> Bool {
    sets.contains { set in
      guard set.allSatisfy({ $0.test(version) }) else {
        return false
      }
      // a pre-release has to be asked for, by a comparator with a pre-release of the same version
      return version.prerelease.isEmpty || set.contains {
        !$0.version.prerelease.isEmpty && $0.version.sameRelease(as: version)
      }
    }
  }

  private static func parseSet(_ text: String) -> [Comparator]? {
    var words = text.split(whereSeparator: { $0.isWhitespace }).map(String.init)

    if words.count == 3 && words[1] == "-" {
      return hyphen(words[0], words[2])
    }

    // an operator may be apart from its version (>= 1.2.3)
    var i = 0
    while i < words.count - 1 {
      if ["<", "<=", ">", ">=", "=", "~", "~>", "^"].contains(words[i]) {
        words[i] += words.remove(at: i + 1)
      }
      i += 1
    }

    var set: [Comparator] = []
    for word in words {
      guard let comparators = parse(word) else {
        return nil
      }
      set += comparators
    }
    return set
  }

  // 1.2.3 - 2.3.4, where a partial end includes everything that starts with it
  private static func hyphen(_ from: String, _ to: String) -> [Comparator]? {
    guard let from = PartialVersion(from, strict: false), let to = PartialVersion(to, strict: false) else {
      return nil
    }

    var set: [Comparator] = []
    if let major = from.major {
      set.append(Comparator(op: .greaterOrEqual, version: SemVer(major, from.minor ?? 0, from.patch ?? 0, from.patch == nil ? [] : from.prerelease)))
    }
    if let major = to.major {
      if let minor = to.minor, let patch = to.patch {
        set.append(Comparator(op: .lessOrEqual, version: SemVer(major, minor, patch, to.prerelease)))
      } else {
        set.append(below(next(major, to.minor)))
      }
    }
    return set
  }

  private static func parse(_ word: String) -> [Comparator]? {
    if word.hasPrefix("^") {
      return PartialVersion(String(word.dropFirst()), strict: false).map(caret)
    }
    if word.hasPrefix("~") {
      return PartialVersion(String(word.dropFirst(word.hasPrefix("~>") ? 2 : 1)), strict: false).map(tilde)
    }

    let op = ["<=", ">=", "<", ">", "="].first(where: { word.hasPrefix($0) }) ?? ""
    guard let partial = PartialVersion(String(word.dropFirst(op.count)), strict: false) else {
      return nil
    }
    return xRange(Operator(rawValue: op) ?? .equal, partial)
  }

  private static func xRange(_ op: Operator, _ v: PartialVersion) -> [Comparator] {
    guard let major = v.major else {
      // nothing is above or below every version
      return op == .less || op == .greater ? [below((0, 0, 0))] : []
    }

    if let minor = v.minor, let patch = v.patch {
      return [Comparator(op: op, version: SemVer(major, minor, patch, v.prerelease))]
    }

    let first = SemVer(major, v.minor ?? 0, 0)
    let after = next(major, v.minor)
    switch op {
    case .greater: return [Comparator(op: .greaterOrEqual, version: SemVer(after.0, after.1, after.2))]
    case .greaterOrEqual: return [Comparator(op: .greaterOrEqual, version: first)]
    case .less: return [below((first.major, first.minor, 0))]
    case .lessOrEqual: return [below(after)]
    case .equal: return [Comparator(op: .greaterOrEqual, version: first), below(after)]
    }
  }

  // the same minor version, or major if that's all there is
  private static func tilde(_ v: PartialVersion) -> [Comparator] {
    guard let major = v.major else {
      return []
    }
    return [from(v), below(next(major, v.minor))]
  }

  // whatever doesn't change the leftmost part that isn't 0
  private static func caret(_ v: PartialVersion) -> [Comparator] {
    guard let major = v.major else {
      return []
    }

    let end: (Int, Int, Int)
    if major > 0 || v.minor == nil {
      end = (major + 1, 0, 0)
    } else if v.minor! > 0 || v.patch == nil {
      end = (0, v.minor! + 1, 0)
    } else {
      end = (0, 0, v.patch! + 1)
    }
    return [from(v), below(end)]
  }

  private static func from(_ v: PartialVersion) -> Comparator {
    Comparator(op: .greaterOrEqual, version: SemVer(v.major ?? 0, v.minor ?? 0, v.patch ?? 0, v.patch == nil ? [] : v.prerelease))
  }

  private static func next(_ major: Int, _ minor: Int?) -> (Int, Int, Int) {
    minor.map { (major, $0 + 1, 0) } ?? (major + 1, 0, 0)
  }

  // -0 is the lowest pre-release, so that a pre-release of the end isn't in the range
  private static func below(_ v: (Int, Int, Int)) -> Comparator {
    Comparator(op: .less, version: SemVer(v.0, v.1, v.2, ["0"]))
  }
}
