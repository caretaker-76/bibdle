import SwiftUI

struct EndView: View {
    let game: GameState
    /// Infinite mode passes this to show a "New Puzzle" button; Daily leaves it nil.
    var onNewPuzzle: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 8) {
            Text(game.status == .won ? "Solved in \(game.guesses.count)!" : "Out of guesses")
                .font(.title2.weight(.bold))
            Text(game.answer.description)
                .font(.headline)
            if let url = BibleLink.youVersionURL(for: game.answer) {
                Link(destination: url) {
                    Label("View in Bible", systemImage: "book")
                }
                .buttonStyle(.borderedProminent)
                .padding(.vertical, 4)
            }
            if let onNewPuzzle {
                Button(action: onNewPuzzle) {
                    Label("New Puzzle", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.bordered)
            } else {
                Text("Come back tomorrow for a new verse.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.fill.tertiary, in: RoundedRectangle(cornerRadius: 12))
    }
}
