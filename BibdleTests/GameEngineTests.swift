import Testing
@testable import Bibdle

struct GameEngineTests {
    let romans8_28 = Reference(book: 45, chapter: 8, verse: 28)

    @Test func exactGuessIsAllGreenAndWins() {
        let fb = GameEngine.evaluate(guess: romans8_28, answer: romans8_28)
        #expect(fb == GuessFeedback(testament: .correct, genre: .correct, book: .correct, chapter: .correct, verse: .correct))
        #expect(fb.isWin)
    }

    @Test func wrongTestamentStillGivesHigherLower() {
        // Genesis 12:5 vs Romans 8:28
        let fb = GameEngine.evaluate(guess: Reference(book: 1, chapter: 12, verse: 5), answer: romans8_28)
        #expect(fb.testament == .incorrect)
        #expect(fb.genre == .incorrect)
        #expect(fb.book == .higher)
        #expect(fb.chapter == .lower)
        #expect(fb.verse == .higher)
        #expect(!fb.isWin)
    }

    @Test func sameGenreDifferentBook() {
        // 1 Corinthians 13:4 vs Romans 8:28
        let fb = GameEngine.evaluate(guess: Reference(book: 46, chapter: 13, verse: 4), answer: romans8_28)
        #expect(fb.testament == .correct)
        #expect(fb.genre == .correct)
        #expect(fb.book == .lower)
        #expect(fb.chapter == .lower)
        #expect(fb.verse == .higher)
    }

    @Test func rightBookAndChapterWrongVerse() {
        let fb = GameEngine.evaluate(guess: Reference(book: 45, chapter: 8, verse: 30), answer: romans8_28)
        #expect(fb.book == .correct)
        #expect(fb.chapter == .correct)
        #expect(fb.verse == .lower)
        #expect(!fb.isWin)
    }

    @Test func sixWrongGuessesLoses() {
        var game = GameState(puzzleNumber: 0, answer: romans8_28)
        for verse in 1...6 {
            #expect(game.status == .playing)
            game.submit(Reference(book: 1, chapter: 1, verse: verse))
        }
        #expect(game.status == .lost)
        #expect(game.guessesRemaining == 0)
        let extra = game.submit(romans8_28)
        #expect(extra == nil)
        #expect(game.guesses.count == 6)
    }

    @Test func correctGuessWinsAndStopsTheGame() {
        var game = GameState(puzzleNumber: 0, answer: romans8_28)
        game.submit(Reference(book: 1, chapter: 1, verse: 1))
        game.submit(romans8_28)
        #expect(game.status == .won)
        let extra = game.submit(Reference(book: 2, chapter: 1, verse: 1))
        #expect(extra == nil)
        #expect(game.guesses.count == 2)
    }
}
