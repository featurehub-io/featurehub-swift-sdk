import AnyCodable
import Foundation

/// One value of a context attribute, or of a strategy it is matched against.
public enum AttributeValue: Equatable {
  case string(String)
  case integer(Int64)
  case number(Double)
  case boolean(Bool)
  case date(Date)

  /// `value` as an attribute value. Nil if it is not a string, number, boolean or date.
  public init?(any value: Any) {
    switch value {
    case let v as AttributeValue: self = v
    case let v as AnyCodable: self.init(any: v.value)
    case let v as String: self = .string(v)
    case let v as Substring: self = .string(String(v))
    case let v as Date: self = .date(v)
    // an NSNumber casts to both a Bool and a number, so ask it which it is
    case let v as NSNumber where type(of: value) is NSNumber.Type:
      if v.isBoolean {
        self = .boolean(v.boolValue)
      } else if v.isFloat {
        self = .number(v.doubleValue)
      } else {
        self = .integer(v.int64Value)
      }
    case let v as Bool: self = .boolean(v)
    case let v as Double: self = .number(v)
    case let v as Float: self = .number(Double(v))
    case let v as any BinaryInteger:
      if let exact = Int64(exactly: v) {
        self = .integer(exact)
      } else {
        self = .number(Double(v))
      }
    default: return nil
    }
  }

  /// the value as it is sent to FeatureHub and compared as a string: numbers are written as JavaScript
  /// writes them (3.0 is "3"), and dates as UTC to the second
  public var text: String {
    switch self {
    case .string(let v): return v
    case .integer(let v): return String(v)
    case .number(let v): return javaScriptString(v)
    case .boolean(let v): return v ? "true" : "false"
    case .date(let v): return IsoDateTime(v).dateTime
    }
  }

  /// JavaScript's idea of whether a value counts as set, used for percentage attributes
  var isTruthy: Bool {
    switch self {
    case .string(let v): return !v.isEmpty
    case .integer(let v): return v != 0
    case .number(let v): return v != 0 && !v.isNaN
    case .boolean(let v): return v
    case .date: return true
    }
  }

  /// A NUMBER attribute's number: a finite number, or a string that is exactly a decimal integer or
  /// fraction. Deliberately not a lenient parse: "12abc", "1e3", ".5" and " 3" are not numbers.
  @_spi(FeatureHub) public var strictNumber: Double? {
    switch self {
    case .integer(let v): return Double(v)
    case .number(let v): return v.isFinite ? v : nil
    case .string(let v): return AttributeValue.strictNumber(v)
    case .boolean, .date: return nil
    }
  }

  static func strictNumber(_ text: String) -> Double? {
    var digits = text.utf8[...]
    if let sign = digits.first, sign == UInt8(ascii: "-") || sign == UInt8(ascii: "+") {
      digits = digits.dropFirst()
    }

    let parts = digits.split(separator: UInt8(ascii: "."), omittingEmptySubsequences: false)
    guard parts.count <= 2, parts.allSatisfy({ part in
      !part.isEmpty && part.allSatisfy { (UInt8(ascii: "0")...UInt8(ascii: "9")).contains($0) }
    }) else {
      return nil
    }

    guard let value = Double(text), value.isFinite else {
      return nil
    }
    return value
  }

  var strictBoolean: Bool? {
    switch self {
    case .boolean(let v): return v
    case .string(let v):
      switch v.lowercased() {
      case "true": return true
      case "false": return false
      default: return nil
      }
    default: return nil
    }
  }

  var instant: IsoDateTime? {
    switch self {
    case .date(let v): return IsoDateTime(v)
    case .string(let v): return IsoDateTime(parsing: v)
    default: return nil
    }
  }
}

/// JavaScript's `String(n)`
internal func javaScriptString(_ value: Double) -> String {
  if value.isNaN {
    return "NaN"
  }
  if value.isInfinite {
    return value > 0 ? "Infinity" : "-Infinity"
  }
  if value == 0 {
    return "0"
  }

  // Swift finds the same shortest digits, but lays them out differently
  let text = "\(abs(value))".lowercased()
  let halves = text.split(separator: "e")
  let mantissa = halves[0].split(separator: ".", omittingEmptySubsequences: false)
  var digits = String(mantissa[0]) + (mantissa.count > 1 ? String(mantissa[1]) : "")
  // where the decimal point is, counted from the start of the digits
  var point = mantissa[0].count + (halves.count > 1 ? Int(halves[1])! : 0)

  while digits.hasPrefix("0") {
    digits.removeFirst()
    point -= 1
  }
  while digits.hasSuffix("0") {
    digits.removeLast()
  }

  let result: String
  if point > 21 || point < -5 {
    let exponent = point - 1
    let fraction = digits.dropFirst()
    result = "\(digits.prefix(1))\(fraction.isEmpty ? "" : ".\(fraction)")e\(exponent < 0 ? "-" : "+")\(abs(exponent))"
  } else if point <= 0 {
    result = "0." + String(repeating: "0", count: -point) + digits
  } else if digits.count <= point {
    result = digits + String(repeating: "0", count: point - digits.count)
  } else {
    result = "\(digits.prefix(point)).\(digits.dropFirst(point))"
  }

  return value < 0 ? "-\(result)" : result
}

/// An instant in UTC, to the second. Strings are only accepted as ISO-8601, and one without an offset
/// is UTC, never the machine's local time.
internal struct IsoDateTime {
  private let seconds: Int

  init(_ date: Date) {
    let interval = date.timeIntervalSince1970.rounded(.down)
    seconds = Int(max(-1e14, min(1e14, interval)))
  }

  private static let pattern = try! NSRegularExpression(
    pattern: #"^([0-9]{4})-([0-9]{2})-([0-9]{2})(?:T([0-9]{2}):([0-9]{2})(?::([0-9]{2})(?:\.[0-9]+)?)?(Z|[+-][0-9]{2}:?[0-9]{2})?)?\z"#,
    options: [.caseInsensitive])

  init?(parsing raw: String) {
    let text = raw.trimmingCharacters(in: .whitespacesAndNewlines) as NSString
    guard let match = IsoDateTime.pattern.firstMatch(in: text as String, range: NSRange(location: 0, length: text.length)) else {
      return nil
    }

    func group(_ i: Int) -> String? {
      let range = match.range(at: i)
      return range.location == NSNotFound ? nil : text.substring(with: range)
    }
    func number(_ i: Int) -> Int {
      group(i).flatMap { Int($0) } ?? 0
    }

    let (month, day, hour, minute, second) = (number(2), number(3), number(4), number(5), number(6))
    guard (1...12).contains(month), day >= 1, hour <= 23, minute <= 59, second <= 59 else {
      return nil
    }
    // a day the month doesn't have isn't rolled over into the next one
    let days = IsoDateTime.days(year: number(1), month: month, day: day)
    guard IsoDateTime.civil(days: days) == (number(1), month, day) else {
      return nil
    }

    var offset = 0
    if let zone = group(7), zone.uppercased() != "Z" {
      let digits = zone.dropFirst().filter { $0 != ":" }
      let (hours, minutes) = (Int(digits.prefix(2))!, Int(digits.suffix(2))!)
      guard hours <= 23, minutes <= 59 else {
        return nil
      }
      offset = (hours * 60 + minutes) * (zone.hasPrefix("-") ? -60 : 60)
    }

    seconds = days * 86400
      + hour * 3600 + minute * 60 + second - offset
  }

  /// YYYY-MM-DD
  var date: String {
    let days = Int((Double(seconds) / 86400).rounded(.down))
    let (year, month, day) = IsoDateTime.civil(days: days)
    return "\(IsoDateTime.pad(year, 4))-\(IsoDateTime.pad(month, 2))-\(IsoDateTime.pad(day, 2))"
  }

  /// YYYY-MM-DDTHH:MM:SSZ
  var dateTime: String {
    let time = ((seconds % 86400) + 86400) % 86400
    return "\(date)T\(IsoDateTime.pad(time / 3600, 2)):\(IsoDateTime.pad(time / 60 % 60, 2)):\(IsoDateTime.pad(time % 60, 2))Z"
  }

  private static func pad(_ value: Int, _ width: Int) -> String {
    let text = String(abs(value))
    return (value < 0 ? "-" : "") + String(repeating: "0", count: max(0, width - text.count)) + text
  }

  // days since 1970-01-01 in the proleptic Gregorian calendar, whatever calendar the device is set to
  private static func days(year: Int, month: Int, day: Int) -> Int {
    let y = month <= 2 ? year - 1 : year
    let era = (y >= 0 ? y : y - 399) / 400
    let yearOfEra = y - era * 400
    let dayOfYear = (153 * (month + (month > 2 ? -3 : 9)) + 2) / 5 + day - 1
    return era * 146097 + yearOfEra * 365 + yearOfEra / 4 - yearOfEra / 100 + dayOfYear - 719468
  }

  private static func civil(days: Int) -> (Int, Int, Int) {
    let z = days + 719468
    let era = (z >= 0 ? z : z - 146096) / 146097
    let dayOfEra = z - era * 146097
    let yearOfEra = (dayOfEra - dayOfEra / 1460 + dayOfEra / 36524 - dayOfEra / 146096) / 365
    let dayOfYear = dayOfEra - (365 * yearOfEra + yearOfEra / 4 - yearOfEra / 100)
    let mp = (5 * dayOfYear + 2) / 153
    let month = mp < 10 ? mp + 3 : mp - 9
    return (yearOfEra + era * 400 + (month <= 2 ? 1 : 0), month, dayOfYear - (153 * mp + 2) / 5 + 1)
  }
}

private extension NSNumber {
  #if canImport(Darwin)
  var isBoolean: Bool { CFGetTypeID(self) == CFBooleanGetTypeID() }
  var isFloat: Bool { CFNumberIsFloatType(self) }
  #else
  // CoreFoundation isn't there to ask, and an Int8 has the same objCType, but there is only one true and one false
  var isBoolean: Bool { self === NSNumber(value: true) || self === NSNumber(value: false) }
  var isFloat: Bool { ["f", "d"].contains(String(cString: objCType)) }
  #endif
}
