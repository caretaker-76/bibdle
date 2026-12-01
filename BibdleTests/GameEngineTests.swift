import Testing
@testable import Bibdle

struct GameEngineTests {
    let romans8_28 = Reference(book: 45, chapter: 8, verse: 28)
    /// Romans has 16 chapters (close = within 2); Romans 8 has 39 verses (close = within 4).
    let romansSize = AnswerSize(chapters: 16, verses: 39)

    @Test func exactGuessIsAllGreenAndWins() {
        let fb = GameEngine.evaluate(guess: romans8_28, answer: romans8_28, size: romansSize)
        #expect(fb == GuessFeedback(testament: .correct, genre: .correct, book: .correct, chapter: .correct, verse: .correct))
        #expect(fb.isWin)
    }

    @Test func wrongTestamentStillGivesHigherLower() {
        // Genesis 12:5 vs Romans 8:28
        let fb = GameEngine.evaluate(guess: Reference(book: 1, chapter: 12, verse: 5), answer: romans8_28, size: romansSize)
        #expect(fb.testament == .incorrect)
        #expect(fb.genre == .incorrect)
        #expect(fb.book == .higher)
        #expect(fb.chapter == .lower)
        #expect(fb.verse == .higher)
        #expect(!fb.isWin)
    }

    @Test func sameGenreDifferentBook() {
        // 1 Corinthians 13:4 vs Romans 8:28
        let fb = GameEngine.evaluate(guess: Reference(book: 46, chapter: 13, verse: 4), answer: romans8_28, size: romansSize)
        #expect(fb.testament == .correct)
        #expect(fb.genre == .correct)
        #expect(fb.book == .lower)
        #expect(fb.chapter == .lower)
        #expect(fb.verse == .higher)
    }

    @Test func rightBookAndChapterWrongVerse() {
        let fb = GameEngine.evaluate(guess: Reference(book: 45, chapter: 8, verse: 30), answer: romans8_28, size: romansSize)
        #expect(fb.book == .correct)
        #expect(fb.chapter == .correct)
        #expect(fb.verse == .closeLower)
        #expect(!fb.isWin)
    }

    @Test(arguments: [(0, 0), (1, 1), (4, 1), (10, 1), (11, 2), (16, 2), (25, 3), (150, 15), (176, 18)])
    func closeToleranceIsTenPercentRoundedUp(count: Int, tolerance: Int) {
        #expect(GameEngine.closeTolerance(for: count) == tolerance)
    }

    @Test func closeEdgesForChapterAndVerse() {
        // Chapter tolerance 2: 6 and 10 are close, 5 and 11 are not.
        #expect(GameEngine.evaluate(guess: Reference(book: 45, chapter: 6, verse: 28), answer: romans8_28, size: romansSize).chapter == .closeHigher)
        #expect(GameEngine.evaluate(guess: Reference(book: 45, chapter: 10, verse: 28), answer: romans8_28, size: romansSize).chapter == .closeLower)
        #expect(GameEngine.evaluate(guess: Reference(book: 45, chapter: 5, verse: 28), answer: romans8_28, size: romansSize).chapter == .higher)
        #expect(GameEngine.evaluate(guess: Reference(book: 45, chapter: 11, verse: 28), answer: romans8_28, size: romansSize).chapter == .lower)
        // Verse tolerance 4: 24 and 32 are close, 23 and 33 are not.
        #expect(GameEngine.evaluate(guess: Reference(book: 45, chapter: 8, verse: 24), answer: romans8_28, size: romansSize).verse == .closeHigher)
        #expect(GameEngine.evaluate(guess: Reference(book: 45, chapter: 8, verse: 32), answer: romans8_28, size: romansSize).verse == .closeLower)
        #expect(GameEngine.evaluate(guess: Reference(book: 45, chapter: 8, verse: 23), answer: romans8_28, size: romansSize).verse == .higher)
        #expect(GameEngine.evaluate(guess: Reference(book: 45, chapter: 8, verse: 33), answer: romans8_28, size: romansSize).verse == .lower)
    }

    @Test func closeAppliesEvenWhenBookIsWrong() {
        // 1 Corinthians 9:27 vs Romans 8:28: different book, but chapter and verse are both near.
        let fb = GameEngine.evaluate(guess: Reference(book: 46, chapter: 9, verse: 27), answer: romans8_28, size: romansSize)
        #expect(fb.book == .lower)
        #expect(fb.chapter == .closeLower)
        #expect(fb.verse == .closeHigher)
    }

    @Test func unknownSizeIsNeverClose() {
        let fb = GameEngine.evaluate(guess: Reference(book: 45, chapter: 7, verse: 27), answer: romans8_28, size: .unknown)
        #expect(fb.chapter == .higher)
        #expect(fb.verse == .higher)
    }

    @Test func sixWrongGuessesLoses() {
        var game = GameState(puzzleNumber: 0, answer: romans8_28)
        for verse in 1...6 {
            #expect(game.status == .playing)
            game.submit(Reference(book: 1, chapter: 1, verse: verse), size: romansSize)
        }
        #expect(game.status == .lost)
        #expect(game.guessesRemaining == 0)
        let extra = game.submit(romans8_28, size: romansSize)
        #expect(extra == nil)
        #expect(game.guesses.count == 6)
    }

    @Test func correctGuessWinsAndStopsTheGame() {
        var game = GameState(puzzleNumber: 0, answer: romans8_28)
        game.submit(Reference(book: 1, chapter: 1, verse: 1), size: romansSize)
        game.submit(romans8_28, size: romansSize)
        #expect(game.status == .won)
        let extra = game.submit(Reference(book: 2, chapter: 1, verse: 1), size: romansSize)
        #expect(extra == nil)
        #expect(game.guesses.count == 2)
    }
}
