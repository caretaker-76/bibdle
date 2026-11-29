import SwiftUI

@main
struct BibdleApp: App {
    @State private var model = GameViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(model: model)
        }
    }
}
