import SwiftUI

struct EndView: View {
    let game: GameState
    /// Infinite mode passes this to show a "New Puzzle" button; Daily leaves it nil.
    var onNewPuzzle: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 8) {
            Text(game.status == .won ? "Solved in \(game.guesses.count)!" : "Out of guesses")
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink)
            Text(game.answer.description)
                .font(.system(.headline, design: .serif))
                .foregroundStyle(Theme.ink)
            if let url = BibleLink.youVersionURL(for: game.answer) {
                Link(destination: url) {
                    Label("View in Bible", systemImage: "book")
                }
                .buttonStyle(InkButtonStyle())
                .padding(.vertical, 4)
            }
            if let onNewPuzzle {
                Button(action: onNewPuzzle) {
                    Label("New Puzzle", systemImage: "arrow.clockwise")
                }
                .buttonStyle(GoldOutlineButtonStyle())
            } else {
                Text("Come back tomorrow for a new verse.")
                    .font(.footnote)
                    .foregroundStyle(Theme.secondaryText)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cornerRadius))
    }
}
