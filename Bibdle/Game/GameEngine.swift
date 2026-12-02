import Foundation

/// Pure scoring logic. No UI or storage, so it is fully unit-testable.
enum GameEngine {
    static let maxGuesses = 6

    /// `size` describes the answer's book and chapter; it sets how near a chapter or verse
    /// guess must be to count as close (yellow). Book is never close: it is ordinal, not a size.
    static func evaluate(guess: Reference, answer: Reference, size: AnswerSize) -> GuessFeedback {
        let guessBook = Books.book(id: guess.book)
        let answerBook = Books.book(id: answer.book)
        return GuessFeedback(
            testament: match(guessBook?.testament, answerBook?.testament),
            genre: match(guessBook?.genre, answerBook?.genre),
            book: compare(guess: guess.book, answer: answer.book),
            chapter: compare(guess: guess.chapter, answer: answer.chapter, tolerance: closeTolerance(for: size.chapters)),
            verse: compare(guess: guess.verse, answer: answer.verse, tolerance: closeTolerance(for: size.verses))
        )
    }

    /// Higher/lower is always relative to the answer: `.higher` = the answer is greater.
    /// A miss by at most `tolerance` is close (`.closeHigher` / `.closeLower`).
    static func compare(guess: Int, answer: Int, tolerance: Int = 0) -> CellResult {
        if guess == answer { return .correct }
        let close = abs(answer - guess) <= tolerance
        if answer > guess { return close ? .closeHigher : .higher }
        return close ? .closeLower : .lower
    }

    /// 10% of `count`, rounded up: 4 chapters → 1, 16 → 2, 25 → 3, 150 → 15.
    /// 0 (no yellow) when the count is unknown.
    static func closeTolerance(for count: Int) -> Int {
        count > 0 ? (count + 9) / 10 : 0
    }

    private static func match<T: Equatable>(_ guess: T?, _ answer: T?) -> CellResult {
        guess != nil && guess == answer ? .correct : .incorrect
    }
}

/// How big the answer's book and chapter are, from the Bible database.
struct AnswerSize: Equatable {
    /// Chapters in the answer's book.
    let chapters: Int
    /// Verses in the answer's chapter.
    let verses: Int

    /// No size known: nothing is ever close.
    static let unknown = AnswerSize(chapters: 0, verses: 0)
}

enum GameStatus: String, Codable {
    case playing, won, lost
}

/// One day's game. Codable so it can be saved after every guess.
struct GameState: Codable, Equatable {
    let puzzleNumber: Int
    let answer: Reference
    private(set) var guesses: [Guess] = []

    init(puzzleNumber: Int, answer: Reference) {
        self.puzzleNumber = puzzleNumber
        self.answer = answer
    }

    var status: GameStatus {
        if guesses.last?.feedback.isWin == true { return .won }
        if guesses.count >= GameEngine.maxGuesses { return .lost }
        return .playing
    }

    var guessesRemaining: Int { max(0, GameEngine.maxGuesses - guesses.count) }

    /// Scores and records a guess. Returns nil (and records nothing) once the game is over.
    @discardableResult
    mutating func submit(_ reference: Reference, size: AnswerSize) -> Guess? {
        guard status == .playing else { return nil }
        let guess = Guess(reference: reference, feedback: GameEngine.evaluate(guess: reference, answer: answer, size: size))
        guesses.append(guess)
        return guess
    }
}
