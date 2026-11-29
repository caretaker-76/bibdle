import Foundation

/// Result for one feedback cell.
/// `higher` means the answer's value is greater than the guess's (the player should go up).
enum CellResult: String, Codable {
    case correct
    case incorrect
    case higher
    case lower

    var isCorrect: Bool { self == .correct }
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
