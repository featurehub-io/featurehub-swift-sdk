import Foundation

/// An IPv4 block, ported from the `netmask` npm package (2.0.2) so that every SDK matches the same
/// addresses. Addresses may be a dotted quad or the shorter long / class A / class B forms, and each
/// part may be decimal, octal (leading 0) or hexadecimal (leading 0x).
internal struct Netmask {
  let network: UInt32
  let mask: UInt32
  let bits: Int

  /// `10.0.0.0/8`, `192.168.1.0/255.255.255.0` or a single address (a /32). Nil if it is not valid.
  init?(_ text: String) {
    let parts = text.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
    let maskText = parts.count > 1 ? parts[1] : ""

    if maskText.isEmpty {
      bits = 32
      mask = .max
    } else if maskText.contains(".") {
      guard let value = Netmask.address(maskText),
            let length = (0...32).first(where: { Netmask.mask(bits: $0) == value }) else {
        return nil
      }
      bits = length
      mask = value
    } else {
      guard let length = Netmask.leadingInteger(maskText), (0...32).contains(length) else {
        return nil
      }
      bits = length
      mask = Netmask.mask(bits: length)
    }

    guard let address = Netmask.address(parts[0]) else {
      return nil
    }
    network = address & mask
  }

  /// true if the whole of `other` is inside this block
  func contains(_ other: Netmask) -> Bool {
    (other.network & mask) == network && ((other.network | ~other.mask) & mask) == network
  }

  private static func mask(bits: Int) -> UInt32 {
    bits == 0 ? 0 : UInt32.max << UInt32(32 - bits)
  }

  // JavaScript's parseInt: leading whitespace, a sign, and then as many digits as there are
  private static func leadingInteger(_ text: String) -> Int? {
    guard let range = text.range(of: #"^\s*[+-]?[0-9]+"#, options: .regularExpression) else {
      return nil
    }
    return Int(text[range].trimmingCharacters(in: .whitespacesAndNewlines))
  }

  static func address(_ text: String) -> UInt32? {
    var values: [UInt32] = []
    for part in text.split(separator: ".", omittingEmptySubsequences: false) {
      guard let value = number(part) else {
        return nil
      }
      values.append(value)
    }

    guard (1...4).contains(values.count), values.dropLast().allSatisfy({ $0 <= 0xff }) else {
      return nil
    }

    // the last part fills whatever the ones before it left
    let lastBits = UInt32(8 * (5 - values.count))
    guard let last = values.last, lastBits == 32 || last < (UInt32(1) << lastBits) else {
      return nil
    }

    return values.dropLast().enumerated().reduce(last) { address, part in
      address | part.element << UInt32(24 - 8 * part.offset)
    }
  }

  private static func number(_ text: Substring) -> UInt32? {
    let digits = text.utf8
    guard !digits.isEmpty, digits.allSatisfy({ $0 < 0x80 && $0 != UInt8(ascii: "+") && $0 != UInt8(ascii: "-") }) else {
      return nil
    }

    if text.hasPrefix("0x") || text.hasPrefix("0X") {
      return UInt32(text.dropFirst(2), radix: 16)
    }
    if text.count > 1 && text.hasPrefix("0") {
      return UInt32(text.dropFirst(), radix: 8)
    }
    return UInt32(text, radix: 10)
  }
}
