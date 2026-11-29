import Foundation

/// Saves the daily game as JSON in Application Support so relaunching keeps progress.
struct GameStore {
    let fileURL: URL

    init(fileURL: URL = GameStore.defaultURL) {
        self.fileURL = fileURL
    }

    static var defaultURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("current-game.json")
    }

    func load() -> GameState? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode(GameState.self, from: data)
    }

    func save(_ state: GameState) {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try JSONEncoder().encode(state).write(to: fileURL, options: .atomic)
        } catch {
            print("GameStore: failed to save game: \(error)")
        }
    }
}
