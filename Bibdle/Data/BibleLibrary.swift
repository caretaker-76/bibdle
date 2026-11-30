import Foundation

/// Opens the Bible database and builds the daily shuffle once, shared by both game modes.
/// Main-actor only (used from the view models).
@MainActor
final class BibleLibrary {
    static let shared = BibleLibrary()

    private var store: BibleStore?
    private var daily: DailyPuzzle?

    func bibleStore() throws -> BibleStore {
        if let store { return store }
        let opened = try BibleStore()
        store = opened
        return opened
    }

    func dailyPuzzle() throws -> DailyPuzzle {
        if let daily { return daily }
        let built = DailyPuzzle(references: try bibleStore().allReferences)
        daily = built
        return built
    }
}
