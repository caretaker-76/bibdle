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

/// After a guess, the input keeps the parts that were right.
@MainActor
struct GuessPrefillTests {
    private func makeModel() -> GameViewModel {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("game.json")
        let model = GameViewModel(mode: .daily, persistence: GameStore(fileURL: url))
        model.refresh()
        return model
    }

    /// Any valid number in `range` other than `avoid`.
    private func other(than avoid: Int, in range: [Int]) -> Int? {
        range.first { $0 != avoid }
    }

    @Test func wrongBookStartsBlank() throws {
        let model = makeModel()
        let answer = try #require(model.game?.answer)
        let wrongBook = try #require(Books.book(id: answer.book == 1 ? 2 : 1))
        model.selectBook(wrongBook)
        model.submitGuess()
        #expect(model.game?.guesses.count == 1)
        #expect(model.selectedBook == nil)
    }

    @Test func correctBookIsKeptAndChapterResets() throws {
        let model = makeModel()
        let answer = try #require(model.game?.answer)
        model.selectBook(Books.book(id: answer.book))
        // Pick a wrong chapter when the book has more than one; otherwise a wrong verse.
        if let wrongChapter = other(than: answer.chapter, in: model.chapterRange) {
            model.chapter = wrongChapter
        } else {
            model.chapter = answer.chapter
            model.verse = try #require(other(than: answer.verse, in: model.verseRange))
        }
        model.submitGuess()
        #expect(model.game?.guesses.count == 1)
        #expect(model.selectedBook?.id == answer.book)
        if model.game?.guesses.last?.feedback.chapter.isCorrect == false {
            #expect(model.chapter == 1)
        }
        #expect(model.verse == 1)
    }

    @Test func correctBookAndChapterAreKept() throws {
        let model = makeModel()
        let answer = try #require(model.game?.answer)
        model.selectBook(Books.book(id: answer.book))
        model.chapter = answer.chapter
        model.verse = try #require(other(than: answer.verse, in: model.verseRange))
        model.submitGuess()
        #expect(model.selectedBook?.id == answer.book)
        #expect(model.chapter == answer.chapter)
        #expect(model.verse == 1)
        #expect(model.canSubmit)
    }
}

/// Picking chapter and verse in either order.
@MainActor
struct ChapterVerseInputTests {
    private func modelWithGenesis() throws -> GameViewModel {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("game.json")
        let model = GameViewModel(mode: .daily, persistence: GameStore(fileURL: url))
        model.refresh()
        model.selectBook(try #require(Books.book(id: 1)))
        return model
    }

    @Test func changingChapterKeepsAVerseThatExists() throws {
        let model = try modelWithGenesis()
        model.verse = 20
        model.chapter = 2 // Genesis 2 has 25 verses
        #expect(model.chapter == 2)
        #expect(model.verse == 20)
    }

    @Test func changingToAShorterChapterUsesItsLastVerse() throws {
        let model = try modelWithGenesis()
        model.verse = 31 // Genesis 1:31
        model.chapter = 2 // Genesis 2 has 25 verses
        #expect(model.verse == 25)
    }

    @Test func pickingANewBookStillResets() throws {
        let model = try modelWithGenesis()
        model.chapter = 3
        model.verse = 10
        model.selectBook(try #require(Books.book(id: 2)))
        #expect(model.chapter == 1)
        #expect(model.verse == 1)
    }
}
