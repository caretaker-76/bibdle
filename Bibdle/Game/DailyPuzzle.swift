import Foundation

/// Picks the verse of the day. Everyone gets the same verse for the same local calendar date:
/// every verse is shuffled once with a fixed seed, and the puzzle number indexes into that order.
///
/// After release, NEVER change `seed`, `launchDate`, or the verse list the shuffle runs over,
/// or every player's daily verse changes.
struct DailyPuzzle {
    static let seed: UInt64 = 0xB1B1_ED1E
    /// Puzzle #0 (shown to players as Puzzle #1). Chosen 2026-11-29; see the design doc.
    static let launchDate = DateComponents(year: 2026, month: 11, day: 28)

    let order: [Reference]

    /// `references` should be every verse in canonical order (BibleStore.allReferences).
    init(references: [Reference], seed: UInt64 = DailyPuzzle.seed) {
        precondition(!references.isEmpty, "DailyPuzzle needs at least one verse")
        order = references.stableShuffled(seed: seed)
    }

    /// Whole days from the launch date to `date`, both taken as local calendar dates.
    /// Negative before launch.
    static func puzzleNumber(for date: Date, calendar: Calendar = .current) -> Int {
        guard let launch = calendar.date(from: launchDate) else { return 0 }
        let from = calendar.startOfDay(for: launch)
        let to = calendar.startOfDay(for: date)
        return calendar.dateComponents([.day], from: from, to: to).day ?? 0
    }

    func reference(forPuzzle number: Int) -> Reference {
        let n = order.count
        return order[((number % n) + n) % n]
    }
}
