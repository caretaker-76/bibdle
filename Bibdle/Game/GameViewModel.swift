import Foundation
import Observation

/// Connects the Bible data, today's puzzle, the saved game and the guess input to the views.
@Observable
final class GameViewModel {
    enum LoadState: Equatable {
        case loading
        case ready
        case failed(String)
    }

    private(set) var loadState: LoadState = .loading
    private(set) var game: GameState?
    private(set) var verseText = ""

    // Guess input
    private(set) var selectedBook: Book?
    var chapter = 1
    var verse = 1

    @ObservationIgnored private var store: BibleStore?
    @ObservationIgnored private var puzzle: DailyPuzzle?
    private let persistence: GameStore

    init(persistence: GameStore = GameStore()) {
        self.persistence = persistence
    }

    // MARK: - Loading

    /// Safe to call repeatedly (e.g. every time the app becomes active):
    /// opens the database once, and only starts a new game when the date has changed.
    func refresh(now: Date = .now) {
        do {
            let store = try self.store ?? BibleStore()
            let puzzle = self.puzzle ?? DailyPuzzle(references: store.allReferences)
            self.store = store
            self.puzzle = puzzle

            let number = DailyPuzzle.puzzleNumber(for: now)
            if game?.puzzleNumber == number, loadState == .ready { return }

            if let saved = persistence.load(), saved.puzzleNumber == number {
                game = saved
            } else {
                let fresh = GameState(puzzleNumber: number, answer: puzzle.reference(forPuzzle: number))
                game = fresh
                persistence.save(fresh)
            }
            verseText = game.flatMap { store.text(for: $0.answer) } ?? ""
            resetInput()
            loadState = .ready
        } catch {
            loadState = .failed(String(describing: error))
        }
    }

    // MARK: - Input

    var chapterRange: [Int] {
        guard let book = selectedBook, let store else { return [] }
        let count = store.chapterCount(book: book.id)
        return count > 0 ? Array(1...count) : []
    }

    var verseRange: [Int] {
        guard let book = selectedBook, let store else { return [] }
        let count = store.verseCount(book: book.id, chapter: chapter)
        return count > 0 ? Array(1...count) : []
    }

    var canSubmit: Bool {
        game?.status == .playing
            && selectedBook != nil
            && chapterRange.contains(chapter)
            && verseRange.contains(verse)
    }

    func selectBook(_ book: Book?) {
        selectedBook = book
        chapter = 1
        verse = 1
    }

    func submitGuess() {
        guard canSubmit, var current = game, let book = selectedBook else { return }
        current.submit(Reference(book: book.id, chapter: chapter, verse: verse))
        game = current
        persistence.save(current)
        resetInput()
    }

    private func resetInput() {
        selectBook(nil)
    }
}
