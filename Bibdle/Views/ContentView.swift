import SwiftUI

/// Bottom tab bar: the daily puzzle and Infinite mode, each with its own game.
/// The settings side menu slides in over both tabs from the left.
struct ContentView: View {
    let daily: GameViewModel
    let infinite: GameViewModel

    @State private var menuOpen = false
    /// Set once the rules have been on screen, so they open by themselves only on first launch.
    @AppStorage(HowToPlayView.seenKey) private var hasSeenHowToPlay = false
    /// Starts open on first launch. Presenting from onAppear instead is too early: the sheet
    /// silently fails to show.
    @State private var showingHowToPlay = !UserDefaults.standard.bool(forKey: HowToPlayView.seenKey)
    /// Live finger movement while the menu is being dragged open or closed.
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let menuWidth = min(320, geo.size.width * 0.82)
            let shown = min(max((menuOpen ? menuWidth : 0) + dragOffset, 0), menuWidth)
            let progress = shown / menuWidth

            ZStack(alignment: .leading) {
                TabView {
                    GameScreen(model: daily, openMenu: { setMenu(open: true) }, openHelp: showHowToPlay)
                        .tabItem { Label("Daily", systemImage: "calendar") }
                    GameScreen(model: infinite, openMenu: { setMenu(open: true) }, openHelp: showHowToPlay)
                        .tabItem { Label("Infinite", systemImage: "infinity") }
                }
                .toolbarBackground(Theme.background, for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)
                .accessibilityHidden(menuOpen)

                // Dims the game; tap or swipe left on it to close.
                Theme.scrim
                    .opacity(0.35 * progress)
                    .ignoresSafeArea()
                    .allowsHitTesting(progress > 0)
                    .onTapGesture { setMenu(open: false) }
                    .gesture(closeDrag(menuWidth: menuWidth))
                    .accessibilityHidden(true)

                SettingsView { setMenu(open: false) }
                    .frame(width: menuWidth)
                    .compositingGroup() // one shadow for the panel, not one per control
                    .shadow(color: Theme.scrim.opacity(0.2 * progress), radius: 12)
                    .offset(x: shown - menuWidth)
                    .simultaneousGesture(closeDrag(menuWidth: menuWidth))
                    .accessibilityHidden(!menuOpen)
                    .accessibilityAction(.escape) { setMenu(open: false) }

                // Swipe right from the left edge to pull the menu open.
                if !menuOpen {
                    Color.clear
                        .frame(width: 20)
                        .frame(maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .gesture(openDrag(menuWidth: menuWidth))
                        .accessibilityHidden(true)
                }
            }
        }
        .sheet(isPresented: $showingHowToPlay) {
            HowToPlayView()
                .onAppear { hasSeenHowToPlay = true }
        }
    }

    private func showHowToPlay() {
        showingHowToPlay = true
    }

    private func setMenu(open: Bool) {
        if open {
            // Put the keyboard away so it doesn't sit over the menu.
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        withAnimation(.snappy(duration: 0.3)) {
            menuOpen = open
            dragOffset = 0
        }
    }

    private func openDrag(menuWidth: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { dragOffset = max(0, $0.translation.width) }
            .onEnded { value in
                let opens = value.translation.width > menuWidth / 3
                    || value.predictedEndTranslation.width > menuWidth / 2
                setMenu(open: opens)
            }
    }

    private func closeDrag(menuWidth: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { value in
                // Only follow mostly-sideways drags, so the menu's own list can still scroll.
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                dragOffset = min(0, value.translation.width)
            }
            .onEnded { value in
                let closes = value.translation.width < -menuWidth / 3
                    || value.predictedEndTranslation.width < -menuWidth / 2
                setMenu(open: !closes)
            }
    }
}

/// One mode's screen: loading, error, or the game.
struct GameScreen: View {
    @Bindable var model: GameViewModel
    /// Opens the settings side menu.
    let openMenu: () -> Void
    /// Opens the How to Play sheet.
    let openHelp: () -> Void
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
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("Bib-dle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: openMenu) {
                        Image(systemName: "line.3.horizontal")
                    }
                    .accessibilityLabel("Settings")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: openHelp) {
                        Image(systemName: "questionmark.circle")
                    }
                    .accessibilityLabel("How to play")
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
    /// Counts wins seen live on this screen; bumping it plays the haptic and confetti.
    /// A game that is already won when the screen appears (e.g. on relaunch) doesn't celebrate again.
    @State private var celebrations = 0
    @State private var showingConfetti = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(model.mode == .daily ? "Puzzle #\(game.puzzleNumber + 1)" : "Infinite · Round \(game.puzzleNumber + 1)")
                        .font(.subheadline)
                        .foregroundStyle(Theme.secondaryText)

                    VerseCardView(text: model.verseText)

                    FeedbackGridView(guesses: game.guesses)

                    if game.status != .playing {
                        EndView(
                            game: game,
                            onNewPuzzle: model.mode == .infinite ? { model.startNewPuzzle() } : nil
                        )
                        .id(Self.endID)
                    }
                }
                .padding()
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background)
            // The guess bar stays on screen (and rides up with the keyboard) instead of
            // sitting below the grid, where players had to scroll to find it.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if game.status == .playing {
                    GuessInputView(model: model)
                        .padding(.horizontal)
                        .padding(.vertical, 10)
                        .background(Theme.background)
                        .overlay(alignment: .top) {
                            Rectangle().fill(Theme.faintBorder).frame(height: 1)
                        }
                }
            }
            // Bring the newest row, or the end screen, into view.
            .onChange(of: game.guesses.count) { old, new in
                guard new > old else { return }
                withAnimation {
                    if game.status == .playing {
                        proxy.scrollTo(FeedbackGridView.rowID(new - 1), anchor: nil)
                    } else {
                        proxy.scrollTo(Self.endID, anchor: .bottom)
                    }
                }
                if game.status == .won { celebrations += 1 }
            }
        }
        .overlay {
            if showingConfetti {
                // New identity per win, so a quick second win starts a fresh burst.
                ConfettiView().id(celebrations)
            }
        }
        // Buzz and pop confetti as soon as the winning guess goes in. Reduce Motion gets the haptic only.
        .sensoryFeedback(.success, trigger: celebrations)
        .task(id: celebrations) {
            guard celebrations > 0, !reduceMotion else { return }
            showingConfetti = true
            try? await Task.sleep(for: .seconds(ConfettiView.duration))
            if !Task.isCancelled { showingConfetti = false }
        }
    }

    private static let endID = "end"
}

#Preview {
    ContentView(daily: GameViewModel(mode: .daily), infinite: GameViewModel(mode: .infinite))
}
