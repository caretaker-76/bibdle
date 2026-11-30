import Foundation
import SQLite3

enum BibleStoreError: Error, CustomStringConvertible {
    case missingDatabase(String)
    case openFailed(String)
    case queryFailed(String)
    case empty

    var description: String {
        switch self {
        case .missingDatabase(let name): "Bible database '\(name).sqlite' is not in the app bundle."
        case .openFailed(let message): "Could not open the Bible database: \(message)"
        case .queryFailed(let message): "Bible database query failed: \(message)"
        case .empty: "The Bible database has no verses."
        }
    }
}

/// Read-only access to a bundled translation (e.g. asv.sqlite).
/// Schema: verses(book INTEGER, chapter INTEGER, verse INTEGER, text TEXT, PRIMARY KEY(book, chapter, verse)).
final class BibleStore {
    private var db: OpaquePointer?

    /// Every verse in canonical order.
    private(set) var allReferences: [Reference] = []
    /// verseCounts[bookId][chapter - 1] = highest verse number in that chapter.
    private(set) var verseCounts: [Int: [Int]] = [:]

    convenience init(resource: String = "asv", bundle: Bundle = .main) throws {
        guard let url = bundle.url(forResource: resource, withExtension: "sqlite") else {
            throw BibleStoreError.missingDatabase(resource)
        }
        try self.init(path: url.path(percentEncoded: false))
    }

    init(path: String) throws {
        guard sqlite3_open_v2(path, &db, SQLITE_OPEN_READONLY, nil) == SQLITE_OK else {
            let message = db.map { String(cString: sqlite3_errmsg($0)) } ?? "unknown error"
            sqlite3_close(db)
            db = nil
            throw BibleStoreError.openFailed(message)
        }
        try loadIndex()
    }

    deinit {
        sqlite3_close(db)
    }

    // MARK: - Lookups

    func chapterCount(book: Int) -> Int {
        verseCounts[book]?.count ?? 0
    }

    func verseCount(book: Int, chapter: Int) -> Int {
        guard let chapters = verseCounts[book], chapter >= 1, chapter <= chapters.count else { return 0 }
        return chapters[chapter - 1]
    }

    func text(for reference: Reference) -> String? {
        let sql = "SELECT text FROM verses WHERE book = ? AND chapter = ? AND verse = ?"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return nil }
        defer { sqlite3_finalize(stmt) }
        sqlite3_bind_int(stmt, 1, Int32(reference.book))
        sqlite3_bind_int(stmt, 2, Int32(reference.chapter))
        sqlite3_bind_int(stmt, 3, Int32(reference.verse))
        guard sqlite3_step(stmt) == SQLITE_ROW, let cString = sqlite3_column_text(stmt, 0) else { return nil }
        return String(cString: cString)
    }

    // MARK: - Index

    /// Reads every (book, chapter, verse) once at launch: ~31k rows, fast.
    private func loadIndex() throws {
        let sql = "SELECT book, chapter, verse FROM verses ORDER BY book, chapter, verse"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw BibleStoreError.queryFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }

        var refs: [Reference] = []
        refs.reserveCapacity(32_000)
        var counts: [Int: [Int]] = [:]

        while sqlite3_step(stmt) == SQLITE_ROW {
            let book = Int(sqlite3_column_int(stmt, 0))
            let chapter = Int(sqlite3_column_int(stmt, 1))
            let verse = Int(sqlite3_column_int(stmt, 2))
            guard chapter >= 1, verse >= 1 else { continue }
            refs.append(Reference(book: book, chapter: chapter, verse: verse))

            // Mutated in place through the dictionary, so the chapter array isn't copied per row.
            while counts[book, default: []].count < chapter { counts[book, default: []].append(0) }
            counts[book]![chapter - 1] = max(counts[book]![chapter - 1], verse)
        }

        guard !refs.isEmpty else { throw BibleStoreError.empty }
        allReferences = refs
        verseCounts = counts
    }
}
