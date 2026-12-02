import Foundation
import Testing
@testable import Bibdle

struct BooksTests {
    @Test func sixtySixBooksInOrder() {
        #expect(Books.all.count == 66)
        #expect(Books.all.map(\.id) == Array(1...66))
        #expect(Books.all.filter { $0.testament == .old }.count == 39)
        #expect(Books.book(id: 1)?.name == "Genesis")
        #expect(Books.book(id: 66)?.name == "Revelation")
        #expect(Books.book(id: 0) == nil)
        #expect(Books.book(id: 67) == nil)
    }

    @Test func genreSizes() {
        let counts = Dictionary(grouping: Books.all, by: \.genre).mapValues(\.count)
        #expect(counts[.law] == 5)
        #expect(counts[.history] == 12)
        #expect(counts[.wisdom] == 5)
        #expect(counts[.majorProphets] == 5)
        #expect(counts[.minorProphets] == 12)
        #expect(counts[.gospels] == 4)
        #expect(counts[.acts] == 1)
        #expect(counts[.paulineEpistles] == 13)
        #expect(counts[.generalEpistles] == 8)
        #expect(counts[.prophecy] == 1)
    }

    @Test(arguments: [
        ("1 cor", "1 Corinthians"),
        ("First Cor", "1 Corinthians"),
        ("II Sam", "2 Samuel"),
        ("ps", "Psalms"),
        ("rev", "Revelation"),
        ("song of songs", "Song of Solomon"),
        ("Gen.", "Genesis"),
    ])
    func searchFindsBook(query: String, expected: String) {
        #expect(Books.search(query).first?.name == expected)
    }

    @Test func emptySearchReturnsNothing() {
        #expect(Books.search("  ").isEmpty)
    }
}

struct BibleStoreTests {
    @Test func bundledDatabaseLoads() throws {
        let store = try BibleStore()
        #expect(!store.allReferences.isEmpty)
        let genesis = Reference(book: 1, chapter: 1, verse: 1)
        #expect(store.text(for: genesis)?.hasPrefix("In the beginning") == true)
        #expect(store.chapterCount(book: 1) >= 1)
        #expect(store.verseCount(book: 1, chapter: 1) >= 1)
        #expect(store.verseCount(book: 1, chapter: 0) == 0)
    }
}

struct GameStoreTests {
    @Test func saveAndLoadRoundTrip() {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("game.json")
        let store = GameStore(fileURL: url)
        #expect(store.load() == nil)

        var game = GameState(puzzleNumber: 7, answer: Reference(book: 43, chapter: 3, verse: 16))
        // John 3 has 36 verses, so verse 14 is close: the close case must survive saving.
        game.submit(Reference(book: 43, chapter: 3, verse: 14), size: AnswerSize(chapters: 21, verses: 36))
        #expect(game.guesses.last?.feedback.verse == .closeHigher)
        store.save(game)
        #expect(store.load() == game)
    }

    /// Games saved before close results existed still load.
    @Test func loadsGameSavedBeforeCloseResults() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("game.json")
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let json = """
        {"puzzleNumber":1,"answer":{"book":43,"chapter":3,"verse":16},"guesses":[{"reference":{"book":1,"chapter":1,"verse":1},\
        "feedback":{"testament":"incorrect","genre":"incorrect","book":"higher","chapter":"higher","verse":"higher"}}]}
        """
        try Data(json.utf8).write(to: url)
        let game = GameStore(fileURL: url).load()
        #expect(game?.guesses.count == 1)
        #expect(game?.guesses.first?.feedback.chapter == .higher)
    }
}

struct BibleLinkTests {
    @Test func oneCodePerBook() {
        #expect(BibleLink.usfmCodes.count == Books.all.count)
        #expect(Set(BibleLink.usfmCodes).count == 66)
    }

    @Test func buildsYouVersionURL() {
        let url = BibleLink.youVersionURL(for: Reference(book: 23, chapter: 3, verse: 1))
        #expect(url?.absoluteString == "https://bible.com/bible/12/ISA.3.1.ASV")
        let john = BibleLink.youVersionURL(for: Reference(book: 43, chapter: 3, verse: 16))
        #expect(john?.absoluteString == "https://bible.com/bible/12/JHN.3.16.ASV")
    }

    @Test func invalidBookHasNoURL() {
        #expect(BibleLink.youVersionURL(for: Reference(book: 67, chapter: 1, verse: 1)) == nil)
    }
}

struct FullBibleTests {
    @Test func bundledDatabaseIsTheFullASV() throws {
        let store = try BibleStore()
        #expect(store.allReferences.count == 31_102)
        #expect(Set(store.allReferences.map(\.book)).count == 66)
        #expect(store.chapterCount(book: 19) == 150)
        #expect(store.verseCount(book: 64, chapter: 1) == 14)
        let john = Reference(book: 43, chapter: 3, verse: 16)
        #expect(store.text(for: john)?.hasPrefix("For God so loved the world") == true)
    }
}
