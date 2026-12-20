import Foundation

/// Lists people can edit (occasions, their own sizes), saved in app settings.
/// Each list is stored as one string with one entry per line, so it works with @AppStorage.
enum TagLists {
    static let occasionsKey = "occasionList"
    static let customSizesKey = "customSizeList"

    /// The starter occasions, used until the person changes the list.
    static var defaultOccasions: String {
        Occasion.allCases.map(\.rawValue).joined(separator: "\n")
    }

    static func decode(_ stored: String) -> [String] {
        stored.split(separator: "\n").map(String.init).filter { !$0.isEmpty }
    }

    static func encode(_ list: [String]) -> String {
        list.joined(separator: "\n")
    }

    /// Adds a trimmed entry if it isn't already there (ignoring case). Returns the new list.
    static func adding(_ entry: String, to list: [String]) -> [String] {
        let trimmed = entry.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              !list.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame })
        else { return list }
        return list + [trimmed]
    }
}
