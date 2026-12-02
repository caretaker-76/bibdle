import Foundation

/// Result for one feedback cell.
/// `higher` means the answer's value is greater than the guess's (the player should go up).
/// The `close` cases are the same directions, but within `GameEngine.closeTolerance` (shown yellow).
enum CellResult: String, Codable {
    case correct
    case incorrect
    case higher
    case lower
    case closeHigher
    case closeLower

    var isCorrect: Bool { self == .correct }
    var isClose: Bool { self == .closeHigher || self == .closeLower }
    /// True when the answer is greater than the guess, close or not.
    var pointsUp: Bool { self == .higher || self == .closeHigher }
    /// True when the answer is less than the guess, close or not.
    var pointsDown: Bool { self == .lower || self == .closeLower }
}

struct GuessFeedback: Codable, Hashable {
    let testament: CellResult
    let genre: CellResult
    let book: CellResult
    let chapter: CellResult
    let verse: CellResult

    var isWin: Bool { book.isCorrect && chapter.isCorrect && verse.isCorrect }
}

struct Guess: Codable, Hashable {
    let reference: Reference
    let feedback: GuessFeedback
}
