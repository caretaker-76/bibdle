import Foundation

enum Testament: String, Codable, CaseIterable {
    case old = "Old"
    case new = "New"

    var shortName: String { self == .old ? "OT" : "NT" }
}

/// The 10 genre groupings from the design doc. Raw values are stable identifiers.
enum Genre: String, Codable, CaseIterable {
    case law
    case history
    case wisdom
    case majorProphets
    case minorProphets
    case gospels
    case acts
    case paulineEpistles
    case generalEpistles
    case prophecy

    var displayName: String {
        switch self {
        case .law: "Law"
        case .history: "History"
        case .wisdom: "Wisdom & Poetry"
        case .majorProphets: "Major Prophets"
        case .minorProphets: "Minor Prophets"
        case .gospels: "Gospels"
        case .acts: "Acts"
        case .paulineEpistles: "Pauline Epistles"
        case .generalEpistles: "General Epistles"
        case .prophecy: "Prophecy"
        }
    }

    /// Compact label for the feedback grid.
    var shortName: String {
        switch self {
        case .law: "Law"
        case .history: "History"
        case .wisdom: "Wisdom"
        case .majorProphets: "Major Pr."
        case .minorProphets: "Minor Pr."
        case .gospels: "Gospels"
        case .acts: "Acts"
        case .paulineEpistles: "Pauline"
        case .generalEpistles: "General Ep."
        case .prophecy: "Prophecy"
        }
    }
}

struct Book: Identifiable, Hashable {
    /// 1...66 in canonical (Protestant) order. Also used for book higher/lower.
    let id: Int
    let name: String
    /// Extra strings the autocomplete matches, e.g. "1 Cor", "First Corinthians".
    let aliases: [String]
    let genre: Genre

    var testament: Testament { id <= 39 ? .old : .new }
}
