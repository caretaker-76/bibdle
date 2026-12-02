import Foundation
import Observation

/// The two ways to play, one tab each.
enum GameMode {
    /// One shared verse per day (DailyPuzzle).
    case daily
    /// A random verse per round, with a new round whenever the player wants one.
    case infinite
}

/// Connects the Bible data, the current puzzle, the saved game and the guess input to the views.
/// One instance per mode. Daily saves its game to disk; Infinite lives only in memory,
/// so a fresh launch starts a new random round.
@MainActor
@Observable
final class GameViewModel {
    enum LoadState: Equatable {
        case loading
        case ready
        case failed(String)
    }

    let mode: GameMode
    private(set) var loadState: LoadState = .loading
    private(set) var game: GameState?
    private(set) var verseText = ""

    // Guess input
    private(set) var selectedBook: Book?
    /// Changing the chapter keeps the chosen verse when the new chapter has it,
    /// so picking verse then chapter works as well as chapter then verse.
    var chapter = 1 {
        didSet { keepVerseInChapter() }
    }
    var verse = 1

    @ObservationIgnored private var store: BibleStore?
    @ObservationIgnored private let library: BibleLibrary
    /// nil in Infinite mode: nothing is saved.
    private let persistence: GameStore?

    /// `library` defaults to `.shared`, resolved here rather than as a default argument
    /// because default arguments aren't evaluated on the main actor.
    init(mode: GameMode = .daily, library: BibleLibrary? = nil, persistence: GameStore? = nil) {
        self.mode = mode
        self.library = library ?? .shared
        self.persistence = mode == .daily ? (persistence ?? GameStore()) : nil
    }

    // MARK: - Loading

    /// Safe to call repeatedly (e.g. every time the app becomes active):
    /// opens the database once. Daily starts a new game only when the date has changed;
    /// Infinite starts a random round on launch, keeps it while the app stays in memory,
    /// and otherwise only changes on `startNewPuzzle()`.
    func refresh(now: Date = .now) {
        do {
            store = try library.bibleStore()
            switch mode {
            case .daily:
                let puzzle = try library.dailyPuzzle()
                let number = DailyPuzzle.puzzleNumber(for: now)
                if game?.puzzleNumber == number, loadState == .ready { return }
                if let saved = persistence?.load(), saved.puzzleNumber == number {
                    begin(saved, save: false)
                } else {
                    begin(GameState(puzzleNumber: number, answer: puzzle.reference(forPuzzle: number)), save: true)
                }
            case .infinite:
                if loadState == .ready { return }
                startNewPuzzle(now: now)
            }
        } catch {
            loadState = .failed(String(describing: error))
        }
    }

    /// Infinite only: replaces the current round with a new random verse.
    /// Never repeats the round just played or today's daily verse.
    func startNewPuzzle(now: Date = .now) {
        guard mode == .infinite, let store else { return }
        var excluded: Set<Reference> = []
        if let current = game?.answer { excluded.insert(current) }
        if let daily = try? library.dailyPuzzle() {
            excluded.insert(daily.reference(forPuzzle: DailyPuzzle.puzzleNumber(for: now)))
        }
        var rng = SystemRandomNumberGenerator()
        let answer = InfinitePuzzle.randomReference(from: store.allReferences, excluding: excluded, using: &rng)
        // In Infinite mode puzzleNumber just counts rounds played: 0, 1, 2...
        begin(GameState(puzzleNumber: (game?.puzzleNumber ?? -1) + 1, answer: answer), save: true)
    }

    private func begin(_ state: GameState, save: Bool) {
        game = state
        if save { persistence?.save(state) }
        verseText = store?.text(for: state.answer) ?? ""
        prefillInput()
        loadState = .ready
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

    /// Drops the verse to the chapter's last verse when the chapter is shorter than it.
    private func keepVerseInChapter() {
        if let last = verseRange.last, verse > last {
            verse = last
        }
    }

    func selectBook(_ book: Book?) {
        selectedBook = book
        chapter = 1
        verse = 1
    }

    func submitGuess() {
        guard canSubmit, var current = game, let book = selectedBook else { return }
        current.submit(Reference(book: book.id, chapter: chapter, verse: verse), size: answerSize(of: current.answer))
        game = current
        persistence?.save(current)
        prefillInput()
    }

    private func answerSize(of answer: Reference) -> AnswerSize {
        guard let store else { return .unknown }
        return AnswerSize(
            chapters: store.chapterCount(book: answer.book),
            verses: store.verseCount(book: answer.book, chapter: answer.chapter)
        )
    }

    /// Starts the next guess from what the last one got right: the book if it was correct,
    /// and the chapter too if that was also correct. Anything wrong starts blank.
    /// Also applies when a saved game is resumed.
    private func prefillInput() {
        guard let last = game?.guesses.last, last.feedback.book.isCorrect else {
            selectBook(nil)
            return
        }
        selectBook(Books.book(id: last.reference.book))
        if last.feedback.chapter.isCorrect {
            chapter = last.reference.chapter
        }
    }
}
