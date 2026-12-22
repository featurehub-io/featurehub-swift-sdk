import Foundation
@preconcurrency import featurehub_swift_sdk

/// changes a todo's title in the ways the features say to for this user
func processTitle(_ stored: String, _ context: any ClientContext) -> String {
    var title = stored

    if title == "buy", let what = context.string("FEATURE_STRING") {
        title += " \(what)"
    }

    if title == "pay", let amount = context.number("FEATURE_NUMBER") {
        title += " \(plain(amount))"
    }

    if title == "find", let json = context.json("FEATURE_JSON"),
       let fields = try? JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any],
       let what = fields["foo"] {
        title += " \(what)"
    }

    return context.enabled("FEATURE_TITLE_TO_UPPERCASE") ? title.uppercased() : title
}

/// a number with no fraction if it is whole
private func plain(_ number: Double) -> String {
    Int64(exactly: number).map { String($0) } ?? String(number)
}
