import Foundation

/// Pure scoring logic. No UI or storage, so it is fully unit-testable.
enum GameEngine {
    static let maxGuesses = 6

    static func evaluate(guess: Reference, answer: Reference) -> GuessFeedback {
        let guessBook = Books.book(id: guess.book)
        let answerBook = Books.book(id: answer.book)
        return GuessFeedback(
            testament: match(guessBook?.testament, answerBook?.testament),
            genre: match(guessBook?.genre, answerBook?.genre),
            book: compare(guess: guess.book, answer: answer.book),
            chapter: compare(guess: guess.chapter, answer: answer.chapter),
            verse: compare(guess: guess.verse, answer: answer.verse)
        )
    }

    /// Higher/lower is always relative to the answer: `.higher` = the answer is greater.
    static func compare(guess: Int, answer: Int) -> CellResult {
        if guess == answer { return .correct }
        return answer > guess ? .higher : .lower
    }

    private static func match<T: Equatable>(_ guess: T?, _ answer: T?) -> CellResult {
        guess != nil && guess == answer ? .correct : .incorrect
    }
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
    mutating func submit(_ reference: Reference) -> Guess? {
        guard status == .playing else { return nil }
        let guess = Guess(reference: reference, feedback: GameEngine.evaluate(guess: reference, answer: answer))
        guesses.append(guess)
        return guess
    }
}
