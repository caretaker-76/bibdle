import SwiftUI

/// Always 6 rows: one per guess (the guessed reference, then a cell per category),
/// then outlined placeholder rows for the guesses still to come.
struct FeedbackGridView: View {
    let guesses: [Guess]
    /// Rows at or past this index were added while the grid was on screen, so their tiles flip in.
    /// Rows that were already there (a restored game, a tab switch) appear without animating.
    @State private var firstAnimatedRow: Int

    init(guesses: [Guess]) {
        self.guesses = guesses
        _firstAnimatedRow = State(initialValue: guesses.count)
    }

    private let columns = ["Testament", "Genre", "Book", "Ch.", "Vs."]

    /// Scroll target for the row at `index`.
    static func rowID(_ index: Int) -> String { "guess-row-\(index)" }

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 4) {
                ForEach(columns, id: \.self) { title in
                    Text(title)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Theme.secondaryText)
                        .frame(maxWidth: .infinity)
                }
            }
            ForEach(Array(guesses.enumerated()), id: \.offset) { index, guess in
                FeedbackRowView(guess: guess, flipsIn: index >= firstAnimatedRow)
                    .id(Self.rowID(index))
            }
            ForEach(guesses.count..<max(guesses.count, GameEngine.maxGuesses), id: \.self) { _ in
                PlaceholderRowView()
            }
        }
        .onChange(of: guesses.count) { old, new in
            // A new game (Infinite's next round, or the next day's puzzle) starts from fewer rows.
            if new < old { firstAnimatedRow = new }
        }
    }
}

struct FeedbackRowView: View {
    let guess: Guess
    var flipsIn = false

    var body: some View {
        let ref = guess.reference
        let book = ref.bookInfo
        let fb = guess.feedback
        VStack(alignment: .leading, spacing: 4) {
            Text(ref.description)
                .font(.caption)
                .foregroundStyle(Theme.secondaryText)
            HStack(spacing: 4) {
                let cells = [
                    FeedbackCell(label: book?.testament.shortName ?? "?", result: fb.testament),
                    FeedbackCell(label: book?.genre.shortName ?? "?", result: fb.genre),
                    FeedbackCell(label: book?.name ?? "?", result: fb.book),
                    FeedbackCell(label: "\(ref.chapter)", result: fb.chapter),
                    FeedbackCell(label: "\(ref.verse)", result: fb.verse),
                ]
                ForEach(cells.indices, id: \.self) { i in
                    if flipsIn {
                        FlipInTile(delay: Double(i) * FlipInTile.stagger, front: cells[i])
                    } else {
                        cells[i]
                    }
                }
            }
        }
    }
}

/// An empty row waiting for a guess: same size as a filled row.
struct PlaceholderRowView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Keeps the caption line's height so rows don't jump when they fill in.
            Text(" ")
                .font(.caption)
            HStack(spacing: 4) {
                ForEach(0..<5, id: \.self) { _ in
                    PlaceholderCell()
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// An empty outlined cell: the placeholder rows, and the back of a tile before it flips.
struct PlaceholderCell: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Theme.card)
            .strokeBorder(Theme.faintBorder, lineWidth: 1)
            .frame(maxWidth: .infinity, minHeight: 44, maxHeight: 44)
    }
}

/// Starts as an empty placeholder and flips over (top to bottom) to reveal `front`.
/// With Reduce Motion on, the result fades in instead.
struct FlipInTile: View {
    static var stagger: Double { 0.25 }
    static var duration: Double { 0.45 }

    let delay: Double
    let front: FeedbackCell
    @State private var angle = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        FlipFaces(angle: angle, front: front)
            .onAppear {
                if reduceMotion {
                    withAnimation(.easeIn(duration: 0.2).delay(delay)) { angle = 180 }
                } else {
                    withAnimation(.easeInOut(duration: Self.duration).delay(delay)) { angle = 180 }
                }
            }
    }

    /// Shows the back for the first half of the turn and the front for the second.
    private struct FlipFaces: View, Animatable {
        var angle: Double
        let front: FeedbackCell
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var animatableData: Double {
            get { angle }
            set { angle = newValue }
        }

        var body: some View {
            if reduceMotion {
                ZStack {
                    PlaceholderCell()
                    front.opacity(angle / 180)
                }
            } else {
                ZStack {
                    if angle < 90 {
                        PlaceholderCell()
                    } else {
                        // Pre-rotated so it reads the right way up once the turn completes.
                        front.rotation3DEffect(.degrees(180), axis: (x: 1, y: 0, z: 0))
                    }
                }
                .rotation3DEffect(.degrees(angle), axis: (x: 1, y: 0, z: 0), perspective: 0.4)
            }
        }
    }
}

struct FeedbackCell: View {
    let label: String
    let result: CellResult
    @AppStorage(Theme.highContrastKey) private var highContrast = false

    var body: some View {
        HStack(spacing: 2) {
            Text(label)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            if let arrow {
                Image(systemName: arrow)
                    .font(.caption2.weight(.bold))
            }
            // High contrast: mark close cells with a symbol too, not just a color.
            if highContrast && result.isClose {
                Image(systemName: "approximately.equal")
                    .font(.caption2.weight(.bold))
            }
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(Theme.cellTextColor(for: result))
        .frame(maxWidth: .infinity, minHeight: 44)
        .padding(.horizontal, 2)
        .background(Theme.cellColor(for: result, highContrast: highContrast), in: RoundedRectangle(cornerRadius: 6))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label), \(accessibilityResult)")
    }

    private var arrow: String? {
        if result.pointsUp { return "arrow.up" }
        if result.pointsDown { return "arrow.down" }
        return nil
    }

    private var accessibilityResult: String {
        switch result {
        case .correct: "correct"
        case .incorrect: "incorrect"
        case .higher: "answer is higher"
        case .lower: "answer is lower"
        case .closeHigher: "close, answer is higher"
        case .closeLower: "close, answer is lower"
        }
    }
}

#Preview {
    FeedbackGridView(guesses: [
        Guess(
            reference: Reference(book: 1, chapter: 12, verse: 5),
            feedback: GameEngine.evaluate(
                guess: Reference(book: 1, chapter: 12, verse: 5),
                answer: Reference(book: 45, chapter: 8, verse: 28),
                size: AnswerSize(chapters: 16, verses: 39)
            )
        ),
    ])
    .padding()
}
