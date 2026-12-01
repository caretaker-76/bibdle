import SwiftUI

/// The rules, shown as a sheet on first launch and from the ? button in the top right.
/// Example cells are real `FeedbackCell`s, so they follow the high contrast setting.
struct HowToPlayView: View {
    /// UserDefaults key: true once the rules have been shown (they open by themselves until then).
    static let seenKey = "hasSeenHowToPlay"

    @Environment(\.dismiss) private var dismiss
    @AppStorage(Theme.highContrastKey) private var highContrast = false

    /// Example: the answer is Romans 8:28 and the player guessed 1 Corinthians 9:27.
    private let example = Guess(
        reference: Reference(book: 46, chapter: 9, verse: 27),
        feedback: GameEngine.evaluate(
            guess: Reference(book: 46, chapter: 9, verse: 27),
            answer: Reference(book: 45, chapter: 8, verse: 28),
            size: AnswerSize(chapters: 16, verses: 39)
        )
    )

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Read the verse and find where it comes from: the book, chapter and verse. You have \(GameEngine.maxGuesses) guesses.")
                        .font(.body)

                    section("Make a guess") {
                        bullet("Type a book in the bar at the bottom and pick it from the list.")
                        bullet("Choose a chapter and verse, then tap Guess.")
                        bullet("If you got the book right, it stays filled in for your next guess (and the chapter too, if that was right).")
                    }

                    section("Read the clues") {
                        Text("Each guess fills a row with five clues: Testament, Genre, Book, Chapter and Verse.")
                        legendRow(.correct, "\(colorNames.correct): correct.")
                        legendRow(.incorrect, "\(colorNames.wrong): wrong.")
                        legendRow(.closeHigher, "\(colorNames.close): close. The chapter or verse is within about 10% of the answer.")
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.up")
                                .font(.body.weight(.bold))
                                .frame(width: 56)
                                .accessibilityHidden(true)
                            Text("The answer is later in the Bible (book) or a higher number (chapter, verse). ↓ means earlier or lower.")
                        }
                    }

                    section("Example") {
                        Text("The answer is Romans 8:28 and you guessed 1 Corinthians 9:27:")
                        FeedbackRowView(guess: example)
                        Text("Same testament and genre. The answer is an earlier book, and its chapter is a little lower and its verse a little higher.")
                            .font(.subheadline)
                            .foregroundStyle(Theme.secondaryText)
                    }

                    section("Two ways to play") {
                        bullet("Daily: one verse a day, the same for everyone.")
                        bullet("Infinite: random verses, as many rounds as you like.")
                    }

                    Button("Start Playing") { dismiss() }
                        .buttonStyle(InkButtonStyle())
                        .padding(.top, 4)
                }
                .foregroundStyle(Theme.ink)
                .padding()
            }
            .background(Theme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("How to Play")
                        .font(.system(.title3, design: .serif).weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .presentationBackground(Theme.background)
    }

    private var colorNames: (correct: String, wrong: String, close: String) {
        highContrast ? ("Blue", "Orange", "Pale yellow with ≈") : ("Green", "Red", "Yellow")
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(.headline, design: .serif))
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("•").foregroundStyle(Theme.accent)
            Text(text)
        }
    }

    private func legendRow(_ result: CellResult, _ text: String) -> some View {
        HStack(spacing: 12) {
            FeedbackCell(label: result.isClose ? "8" : "", result: result)
                .frame(width: 56)
                .accessibilityHidden(true)
            Text(text)
        }
    }
}

#Preview {
    HowToPlayView()
}
