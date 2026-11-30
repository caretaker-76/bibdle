import SwiftUI

@main
struct BibdleApp: App {
    @State private var daily = GameViewModel(mode: .daily)
    @State private var infinite = GameViewModel(mode: .infinite)

    var body: some Scene {
        WindowGroup {
            ContentView(daily: daily, infinite: infinite)
                .tint(Theme.accent)
        }
    }
}
