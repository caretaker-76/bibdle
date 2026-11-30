import Foundation
import Testing
@testable import Bibdle

struct InfinitePuzzleTests {
    private let refs = (1...5).map { Reference(book: 1, chapter: 1, verse: $0) }

    @Test func picksFromTheList() {
        var rng = SplitMix64(seed: 1)
        for _ in 0..<50 {
            #expect(refs.contains(InfinitePuzzle.randomReference(from: refs, using: &rng)))
        }
    }

    @Test func neverPicksExcluded() {
        var rng = SplitMix64(seed: 2)
        let excluded: Set = [refs[0], refs[1], refs[2], refs[3]]
        for _ in 0..<50 {
            #expect(InfinitePuzzle.randomReference(from: refs, excluding: excluded, using: &rng) == refs[4])
        }
    }

    @Test func everythingExcludedStillReturnsAVerse() {
        var rng = SplitMix64(seed: 3)
        let pick = InfinitePuzzle.randomReference(from: refs, excluding: Set(refs), using: &rng)
        #expect(refs.contains(pick))
    }

    @MainActor
    @Test func infiniteModeNeverSaves() {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("game.json")
        let model = GameViewModel(mode: .infinite, persistence: GameStore(fileURL: url))
        model.refresh()
        #expect(model.game != nil)
        model.startNewPuzzle()
        #expect(model.game?.puzzleNumber == 1)
        #expect(!FileManager.default.fileExists(atPath: url.path))
    }
}
