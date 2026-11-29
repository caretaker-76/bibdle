import SwiftUI

struct ContentView: View {
    @Bindable var model: GameViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            Group {
                switch model.loadState {
                case .loading:
                    ProgressView()
                case .failed(let message):
                    ContentUnavailableView(
                        "Couldn't load the Bible",
                        systemImage: "exclamationmark.triangle",
                        description: Text(message)
                    )
                case .ready:
                    if let game = model.game {
                        GameView(model: model, game: game)
                    }
                }
            }
            .navigationTitle("Bib-dle")
            .navigationBarTitleDisplayMode(.inline)
        }
        // Loads on launch, and starts the new day's puzzle when the app comes back after midnight.
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active { model.refresh() }
        }
    }
}

struct GameView: View {
    @Bindable var model: GameViewModel
    let game: GameState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Puzzle #\(game.puzzleNumber + 1)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                VerseCardView(text: model.verseText)

                FeedbackGridView(guesses: game.guesses)

                if game.status == .playing {
                    Text("\(game.guessesRemaining) of \(GameEngine.maxGuesses) guesses left")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    GuessInputView(model: model)
                } else {
                    EndView(game: game)
                }
            }
            .padding()
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

#Preview {
    ContentView(model: GameViewModel())
}
