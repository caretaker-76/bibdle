import Foundation
import os

/// Saves the daily game as JSON in Application Support so relaunching keeps progress.
struct GameStore {
    private static let logger = Logger(subsystem: "com.caretaker76.bibdle", category: "GameStore")

    let fileURL: URL

    init(fileURL: URL = GameStore.defaultURL) {
        self.fileURL = fileURL
    }

    static var defaultURL: URL {
        URL.applicationSupportDirectory.appending(path: "current-game.json")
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
            Self.logger.error("Failed to save game: \(error, privacy: .public)")
        }
    }
}
