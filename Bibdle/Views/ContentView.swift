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
        .toolbarBackground(Theme.background, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}

/// One mode's screen: loading, error, or the game.
struct GameScreen: View {
    @Bindable var model: GameViewModel
    @Environment(\.scenePhase) private var scenePhase
    @State private var showingSettings = false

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
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("Bib-dle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "line.3.horizontal")
                    }
                    .accessibilityLabel("Settings")
                }
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Image(systemName: "book.closed.fill")
                            .font(.subheadline)
                            .foregroundStyle(Theme.accent)
                        Text("Bib-dle")
                            .font(.system(.title3, design: .serif).weight(.semibold))
                            .foregroundStyle(Theme.ink)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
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
                    .foregroundStyle(Theme.secondaryText)

                VerseCardView(text: model.verseText)

                FeedbackGridView(guesses: game.guesses)

                if game.status == .playing {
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
        .background(Theme.background)
    }
}

#Preview {
    ContentView(daily: GameViewModel(mode: .daily), infinite: GameViewModel(mode: .infinite))
}
