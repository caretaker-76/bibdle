import Foundation

/// The 66 books of the Protestant canon, in order.
/// Keep in sync with `BOOK_NAMES` in Tools/build_bible_db.py (ids must match the database).
enum Books {
    static let all: [Book] = [
        // Old Testament
        make(1, "Genesis", .law, ["Gen", "Gn"]),
        make(2, "Exodus", .law, ["Exod", "Ex"]),
        make(3, "Leviticus", .law, ["Lev", "Lv"]),
        make(4, "Numbers", .law, ["Num", "Nm"]),
        make(5, "Deuteronomy", .law, ["Deut", "Dt"]),
        make(6, "Joshua", .history, ["Josh"]),
        make(7, "Judges", .history, ["Judg", "Jdg"]),
        make(8, "Ruth", .history),
        make(9, "1 Samuel", .history, ["1 Sam"]),
        make(10, "2 Samuel", .history, ["2 Sam"]),
        make(11, "1 Kings", .history, ["1 Kgs"]),
        make(12, "2 Kings", .history, ["2 Kgs"]),
        make(13, "1 Chronicles", .history, ["1 Chr"]),
        make(14, "2 Chronicles", .history, ["2 Chr"]),
        make(15, "Ezra", .history),
        make(16, "Nehemiah", .history, ["Neh"]),
        make(17, "Esther", .history, ["Esth"]),
        make(18, "Job", .wisdom),
        make(19, "Psalms", .wisdom, ["Psalm", "Ps", "Psa"]),
        make(20, "Proverbs", .wisdom, ["Prov", "Prv"]),
        make(21, "Ecclesiastes", .wisdom, ["Eccl", "Qoheleth"]),
        make(22, "Song of Solomon", .wisdom, ["Song of Songs", "Song", "Canticles"]),
        make(23, "Isaiah", .majorProphets, ["Isa"]),
        make(24, "Jeremiah", .majorProphets, ["Jer"]),
        make(25, "Lamentations", .majorProphets, ["Lam"]),
        make(26, "Ezekiel", .majorProphets, ["Ezek"]),
        make(27, "Daniel", .majorProphets, ["Dan"]),
        make(28, "Hosea", .minorProphets, ["Hos"]),
        make(29, "Joel", .minorProphets),
        make(30, "Amos", .minorProphets),
        make(31, "Obadiah", .minorProphets, ["Obad"]),
        make(32, "Jonah", .minorProphets),
        make(33, "Micah", .minorProphets, ["Mic"]),
        make(34, "Nahum", .minorProphets, ["Nah"]),
        make(35, "Habakkuk", .minorProphets, ["Hab"]),
        make(36, "Zephaniah", .minorProphets, ["Zeph"]),
        make(37, "Haggai", .minorProphets, ["Hag"]),
        make(38, "Zechariah", .minorProphets, ["Zech"]),
        make(39, "Malachi", .minorProphets, ["Mal"]),
        // New Testament
        make(40, "Matthew", .gospels, ["Matt", "Mt"]),
        make(41, "Mark", .gospels, ["Mk"]),
        make(42, "Luke", .gospels, ["Lk"]),
        make(43, "John", .gospels, ["Jn"]),
        make(44, "Acts", .acts, ["Acts of the Apostles"]),
        make(45, "Romans", .paulineEpistles, ["Rom"]),
        make(46, "1 Corinthians", .paulineEpistles, ["1 Cor"]),
        make(47, "2 Corinthians", .paulineEpistles, ["2 Cor"]),
        make(48, "Galatians", .paulineEpistles, ["Gal"]),
        make(49, "Ephesians", .paulineEpistles, ["Eph"]),
        make(50, "Philippians", .paulineEpistles, ["Phil"]),
        make(51, "Colossians", .paulineEpistles, ["Col"]),
        make(52, "1 Thessalonians", .paulineEpistles, ["1 Thess"]),
        make(53, "2 Thessalonians", .paulineEpistles, ["2 Thess"]),
        make(54, "1 Timothy", .paulineEpistles, ["1 Tim"]),
        make(55, "2 Timothy", .paulineEpistles, ["2 Tim"]),
        make(56, "Titus", .paulineEpistles),
        make(57, "Philemon", .paulineEpistles, ["Phlm"]),
        make(58, "Hebrews", .generalEpistles, ["Heb"]),
        make(59, "James", .generalEpistles, ["Jas"]),
        make(60, "1 Peter", .generalEpistles, ["1 Pet"]),
        make(61, "2 Peter", .generalEpistles, ["2 Pet"]),
        make(62, "1 John", .generalEpistles, ["1 Jn"]),
        make(63, "2 John", .generalEpistles, ["2 Jn"]),
        make(64, "3 John", .generalEpistles, ["3 Jn"]),
        make(65, "Jude", .generalEpistles),
        make(66, "Revelation", .prophecy, ["Revelations", "Rev", "Apocalypse"]),
    ]

    static func book(id: Int) -> Book? {
        guard (1...all.count).contains(id) else { return nil }
        return all[id - 1]
    }

    /// Autocomplete: books whose name or alias starts with the query come first,
    /// then books that merely contain it. Each group stays in canonical order.
    static func search(_ query: String) -> [Book] {
        let q = normalize(query)
        guard !q.isEmpty else { return [] }
        var prefixMatches: [Book] = []
        var containsMatches: [Book] = []
        for book in all {
            let keys = ([book.name] + book.aliases).map(normalize)
            if keys.contains(where: { $0.hasPrefix(q) }) {
                prefixMatches.append(book)
            } else if keys.contains(where: { $0.contains(q) }) {
                containsMatches.append(book)
            }
        }
        return prefixMatches + containsMatches
    }

    /// Lowercased, with spaces and periods removed: "1 Cor." -> "1cor".
    static func normalize(_ s: String) -> String {
        s.lowercased().filter { !$0.isWhitespace && $0 != "." }
    }

    private static func make(_ id: Int, _ name: String, _ genre: Genre, _ aliases: [String] = []) -> Book {
        Book(id: id, name: name, aliases: aliases + numberedAliases(for: name), genre: genre)
    }

    /// "1 Samuel" also matches "First Samuel" and "I Samuel".
    private static func numberedAliases(for name: String) -> [String] {
        let words: [Character: (String, String)] = ["1": ("First", "I"), "2": ("Second", "II"), "3": ("Third", "III")]
        guard name.count > 2,
              let first = name.first,
              let pair = words[first],
              name.dropFirst().first == " " else { return [] }
        let rest = name.dropFirst(2)
        return ["\(pair.0) \(rest)", "\(pair.1) \(rest)"]
    }
}
