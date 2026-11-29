import SwiftUI

/// One row per guess: the guessed reference, then a cell per category.
struct FeedbackGridView: View {
    let guesses: [Guess]

    private let columns = ["Test.", "Genre", "Book", "Ch.", "Vs."]

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 4) {
                ForEach(columns, id: \.self) { title in
                    Text(title)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            ForEach(Array(guesses.enumerated()), id: \.offset) { _, guess in
                FeedbackRowView(guess: guess)
            }
        }
    }
}

struct FeedbackRowView: View {
    let guess: Guess

    var body: some View {
        let ref = guess.reference
        let book = ref.bookInfo
        let fb = guess.feedback
        VStack(alignment: .leading, spacing: 4) {
            Text(ref.description)
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 4) {
                FeedbackCell(label: book?.testament.shortName ?? "?", result: fb.testament)
                FeedbackCell(label: book?.genre.shortName ?? "?", result: fb.genre)
                FeedbackCell(label: book?.name ?? "?", result: fb.book)
                FeedbackCell(label: "\(ref.chapter)", result: fb.chapter)
                FeedbackCell(label: "\(ref.verse)", result: fb.verse)
            }
        }
    }
}

struct FeedbackCell: View {
    let label: String
    let result: CellResult

    var body: some View {
        HStack(spacing: 2) {
            Text(label)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            if let arrow {
                Image(systemName: arrow)
                    .font(.caption2.weight(.bold))
            }
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, minHeight: 44)
        .padding(.horizontal, 2)
        .background(result.isCorrect ? Color.green : Color.red, in: RoundedRectangle(cornerRadius: 6))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label), \(accessibilityResult)")
    }

    private var arrow: String? {
        switch result {
        case .higher: "arrow.up"
        case .lower: "arrow.down"
        case .correct, .incorrect: nil
        }
    }

    private var accessibilityResult: String {
        switch result {
        case .correct: "correct"
        case .incorrect: "incorrect"
        case .higher: "answer is higher"
        case .lower: "answer is lower"
        }
    }
}

#Preview {
    FeedbackGridView(guesses: [
        Guess(
            reference: Reference(book: 1, chapter: 12, verse: 5),
            feedback: GameEngine.evaluate(
                guess: Reference(book: 1, chapter: 12, verse: 5),
                answer: Reference(book: 45, chapter: 8, verse: 28)
            )
        ),
    ])
    .padding()
}
