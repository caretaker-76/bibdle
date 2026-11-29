import SwiftUI

/// Bottom tab bar: the daily puzzle and Infinite mode, each with its own game.
struct ContentView: View {
    let daily: GameViewModel
    let infinite: GameViewModel

    var body: some View {
        TabView {
            GameScreen(model: daily)
                .tabItem { Label("Daily", systemImage: "calendar") }
            GameScreen(model: infinite)
                .tabItem { Label("Infinite", systemImage: "infinity") }
        }
    }
}

/// One mode's screen: loading, error, or the game.
struct GameScreen: View {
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
                Text(model.mode == .daily ? "Puzzle #\(game.puzzleNumber + 1)" : "Infinite · Round \(game.puzzleNumber + 1)")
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
                    EndView(
                        game: game,
                        onNewPuzzle: model.mode == .infinite ? { model.startNewPuzzle() } : nil
                    )
                }
            }
            .padding()
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

#Preview {
    ContentView(daily: GameViewModel(mode: .daily), infinite: GameViewModel(mode: .infinite))
}
