import Foundation
import Testing
@testable import Bibdle

struct DailyPuzzleTests {
    @Test func splitMixMatchesReferenceValues() {
        // Published SplitMix64 outputs for seed 0 (also checked against a Python implementation).
        var rng = SplitMix64(seed: 0)
        #expect(rng.next() == 0xE220_A839_7B1D_CDAF)
        #expect(rng.next() == 0x6E78_9E6A_A1B9_65F4)
    }

    @Test func shuffleIsStable() {
        // Expected order computed independently in Python with the same algorithm.
        #expect(Array(0..<10).stableShuffled(seed: 42) == [0, 9, 5, 8, 6, 4, 7, 2, 1, 3])
    }

    @Test func sameDateGivesSameVerse() {
        let refs = (1...50).map { Reference(book: 1, chapter: 1, verse: $0) }
        let a = DailyPuzzle(references: refs)
        let b = DailyPuzzle(references: refs)
        for n in 0..<20 {
            #expect(a.reference(forPuzzle: n) == b.reference(forPuzzle: n))
        }
    }

    @Test func puzzleIndexWrapsIncludingNegatives() {
        let refs = (1...3).map { Reference(book: 1, chapter: 1, verse: $0) }
        let puzzle = DailyPuzzle(references: refs)
        #expect(puzzle.reference(forPuzzle: 3) == puzzle.reference(forPuzzle: 0))
        #expect(puzzle.reference(forPuzzle: -1) == puzzle.reference(forPuzzle: 2))
    }

    @Test func puzzleNumberCountsLocalDays() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "America/Chicago"))
        let launch = try #require(calendar.date(from: DailyPuzzle.launchDate))
        let launchEvening = try #require(calendar.date(byAdding: .hour, value: 23, to: launch))
        let nextMorning = try #require(calendar.date(byAdding: .hour, value: 25, to: launch))
        let tenDaysLater = try #require(calendar.date(byAdding: .day, value: 10, to: launch))

        #expect(DailyPuzzle.puzzleNumber(for: launch, calendar: calendar) == 0)
        #expect(DailyPuzzle.puzzleNumber(for: launchEvening, calendar: calendar) == 0)
        #expect(DailyPuzzle.puzzleNumber(for: nextMorning, calendar: calendar) == 1)
        #expect(DailyPuzzle.puzzleNumber(for: tenDaysLater, calendar: calendar) == 10)
    }
}
