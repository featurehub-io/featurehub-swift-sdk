import Foundation

/// Strategies' patterns are ECMAScript regular expressions, but Foundation's are ICU's, which differ in
/// what \d, \w, \b, $ and a few others mean. This rewrites one as the other.
internal enum JavaScriptRegex {
  private final class Entry {
    let regex: NSRegularExpression?
    init(_ regex: NSRegularExpression?) {
      self.regex = regex
    }
  }

  private static let cache: NSCache<NSString, Entry> = {
    let cache = NSCache<NSString, Entry>()
    cache.countLimit = 500
    return cache
  }()

  /// true if the pattern is found anywhere in the text. An invalid pattern never matches.
  static func search(_ pattern: String, in text: String) -> Bool {
    let entry: Entry
    if let cached = cache.object(forKey: pattern as NSString) {
      entry = cached
    } else {
      entry = Entry(translate(pattern).flatMap { try? NSRegularExpression(pattern: $0) })
      cache.setObject(entry, forKey: pattern as NSString)
    }

    let units = codeUnits(text)
    return entry.regex?.firstMatch(in: units, range: NSRange(location: 0, length: (units as NSString).length)) != nil
  }

  // JavaScript matches UTF-16 code units, so . is half of an emoji, but ICU matches whole characters. So each half
  // becomes a character of its own, from the last of the ones that are for private use. None of those can be in the
  // text already, as they are two halves themselves.
  private static func codeUnits(_ text: String) -> String {
    guard text.unicodeScalars.contains(where: { $0.value > 0xffff }) else {
      return text
    }
    var units = String.UnicodeScalarView()
    for scalar in text.unicodeScalars {
      if scalar.value > 0xffff {
        units.append(contentsOf: scalar.utf16.map { privateUse(UInt32($0)) })
      } else {
        units.append(scalar)
      }
    }
    return String(units)
  }

  private static func privateUse(_ surrogate: UInt32) -> Unicode.Scalar {
    Unicode.Scalar(surrogate + 0x100000)!
  }

  // in JavaScript the halves come between U+D7FF and U+E000, but what we use for them comes after everything else. So
  // a range that has some of them, and others, has to be two. Returns false if it is backwards.
  private static func splitRange(_ out: inout String, _ highAt: Int, _ low: UInt32, _ high: UInt32) -> Bool {
    func insert(_ scalars: [Unicode.Scalar]) {
      out.unicodeScalars.insert(contentsOf: scalars, at: out.unicodeScalars.index(out.startIndex, offsetBy: highAt))
    }
    let halves: ClosedRange<UInt32> = 0x10d800...0x10dfff
    let (first, last) = (Unicode.Scalar(halves.lowerBound)!, Unicode.Scalar(halves.upperBound)!)
    switch (halves.contains(low), halves.contains(high)) {
    case (true, false):
      if high < 0xe000 { return false }
      insert([last, "\u{E000}", "-"])
    case (false, true):
      if low >= 0xe000 { return false }
      insert(["\u{D7FF}", first, "-"])
    case (false, false):
      if low < 0xd800 && high >= 0xe000 { out.unicodeScalars.append(contentsOf: [first, "-", last]) }
    case (true, true): break
    }
    return true
  }

  private static let word = "A-Za-z0-9_"
  private static let space = #"\t\n\u000B\f\r\p{Z}\uFEFF"#

  static func translate(_ pattern: String) -> String? {
    let chars = Array(codeUnits(pattern))
    // without any names \k is just the letter
    let hasNames = pattern.range(of: #"\(\?<[^=!]"#, options: .regularExpression) != nil
    var out = ""
    var i = 0
    var inClass = false
    // in a class, whether the last thing was \d, \w or \s, which can't be either end of a range
    var afterSet = false
    // in a class, how much of a range there might be: nothing, what could be its start, or that and the hyphen
    var range = 0
    // in a class, the last character there was, and where the end of a range is once there has been its hyphen
    var last: UInt32 = 0
    var highAt: Int?
    // the groups that are open: where each starts in what we have written, and what sort it is
    var groups: [(start: Int, lookahead: Bool, lookbehind: Bool)] = []

    while i < chars.count {
      let c = chars[i]
      let next = i + 1 < chars.count ? chars[i + 1] : nil

      if c == "\\" {
        guard let escaped = next else {
          return nil
        }
        i += 2
        afterSet = "dDwWsS".contains(escaped)
        var character: UInt32? // from its digits
        range = range == 2 ? 0 : 1
        switch escaped {
        case "d": out += inClass ? "0-9" : "[0-9]"
        case "D": out += "[^0-9]"
        case "w": out += inClass ? word : "[\(word)]"
        case "W": out += "[^\(word)]"
        case "s": out += inClass ? space : "[\(space)]"
        case "S": out += "[^\(space)]"
        case "b":
          // inside a class it is a backspace
          out += inClass ? #"\u0008"#
            : "(?:(?<=[\(word)])(?![\(word)])|(?<![\(word)])(?=[\(word)]))"
        case "B":
          out += "(?:(?<=[\(word)])(?=[\(word)])|(?<![\(word)])(?![\(word)]))"
        case "v": out += #"\u000B"#
        case "0" where !(i < chars.count && chars[i].isNumber): out += #"\u0000"#
        case "x", "u":
          // without its digits it is just the letter
          let digits = chars[i...].prefix(escaped == "x" ? 2 : 4)
          if digits.count == (escaped == "x" ? 2 : 4) && digits.allSatisfy({ $0.isASCII && $0.isHexDigit }) {
            let unit = UInt32(String(digits), radix: 16)!
            if (0xd800...0xdfff).contains(unit) {
              out.unicodeScalars.append(privateUse(unit))
              character = privateUse(unit).value
            } else {
              out += "\\\(escaped)" + String(digits)
              character = unit
            }
            i += digits.count
          } else {
            out.append(escaped)
          }
        case "n", "r", "t", "f", "c": out += "\\\(escaped)"
        case "k" where hasNames: out += "\\k"
        // any other letter is itself, where ICU would give some of them a meaning
        case _ where escaped.isASCII && escaped.isLetter: out.append(escaped)
        default: out += "\\\(escaped)"
        }
        if inClass {
          // the ones that stand for another character are all of low ones
          let value = character ?? (escaped.isASCII ? 0 : escaped.unicodeScalars.first!.value)
          if let at = highAt, !splitRange(&out, at, last, value) {
            return nil
          }
          (last, highAt) = (value, nil)
        }
        continue
      }

      if inClass {
        switch c {
        case "]":
          inClass = false
          out += "]"
        // these start nested sets and set operations in ICU
        case "[", "&", "~": out += "\\\(c)"
        case "-" where range == 1 && next != "]":
          let beforeSet = next == "\\" && i + 2 < chars.count && "dDwWsS".contains(chars[i + 2])
          out += afterSet || beforeSet ? "\\-" : "-"
          highAt = afterSet || beforeSet ? nil : out.unicodeScalars.count
          range = 2
          i += 1
          continue
        case "-": out += "\\-"
        default: out.append(c)
        }
        if c != "]" {
          if let at = highAt, !splitRange(&out, at, last, c.unicodeScalars.first!.value) {
            return nil
          }
          (last, highAt) = (c.unicodeScalars.last!.value, nil)
        }
        afterSet = false
        range = range == 2 ? 0 : 1
        i += 1
        continue
      }

      switch c {
      case "(" where next == "?" && !isGroup(chars[(i + 2)...]):
        return nil // inline flags, comments and atomic groups, which JavaScript doesn't have either
      case "(":
        let kind = next == "?" ? chars[(i + 2)...].prefix(2) : []
        groups.append((out.unicodeScalars.count, kind.first == "=" || kind.first == "!", kind.first == "<" && "=!".contains(kind.last!)))
        out += "("
      case ")":
        out += ")"
        if let group = groups.popLast(), let next = next, "*+?".contains(next) || (next == "{" && isQuantifier(chars, i + 1)) {
          if group.lookbehind {
            return nil // which can't be repeated
          }
          if group.lookahead {
            // it can, but ICU doesn't repeat it unless it is in a group of its own
            let start = out.unicodeScalars.index(out.startIndex, offsetBy: group.start)
            out.insert(contentsOf: "(?:", at: start)
            out += ")"
          }
        }
      case "[":
        let negated = next == "^"
        let first = i + (negated ? 2 : 1)
        if first < chars.count && chars[first] == "]" { // [] matches nothing, and [^] anything
          out += negated ? #"[\s\S]"# : "(?!)"
          i = first + 1
          continue
        }
        inClass = true
        highAt = nil
        afterSet = false
        range = 0
        out += negated ? "[^" : "["
        i = first
        continue
      case ".": out += #"[^\n\r\u2028\u2029]"#
      case "$": out += #"\z"#
      case "{" where !isQuantifier(chars, i): out += "\\{"
      case "}" where !closesQuantifier(chars, i): out += "\\}"
      case "+" where i > 1 && "+*?}".contains(chars[i - 1]) && chars[i - 2] != "\\"
        && (chars[i - 1] != "}" || closesQuantifier(chars, i - 1)):
        return nil // a possessive quantifier, which JavaScript doesn't have
      default: out.append(c)
      }
      i += 1
    }

    return inClass ? nil : out
  }

  // whether what follows (? is something JavaScript has
  private static func isGroup(_ rest: ArraySlice<Character>) -> Bool {
    switch rest.first {
    case ":", "=", "!": return true
    case "<": return rest.count > 1 // a lookbehind or a name
    default: return false
    }
  }

  // {n}, {n,} or {n,m}, anything else in braces is just text
  private static func isQuantifier(_ chars: [Character], _ open: Int) -> Bool {
    guard let close = chars[open...].firstIndex(of: "}") else {
      return false
    }
    let parts = String(chars[(open + 1)..<close]).split(separator: ",", omittingEmptySubsequences: false)
    guard parts.count <= 2, !parts[0].isEmpty else {
      return false
    }
    return parts.allSatisfy { $0.allSatisfy { ("0"..."9").contains($0) } }
  }

  private static func closesQuantifier(_ chars: [Character], _ close: Int) -> Bool {
    guard let open = chars[..<close].lastIndex(of: "{"), open == 0 || chars[open - 1] != "\\" else {
      return false
    }
    return isQuantifier(chars, open)
  }
}
