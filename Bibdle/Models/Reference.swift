import Foundation

/// A single verse location. `book` is the canonical book id (1...66).
struct Reference: Hashable, Codable, CustomStringConvertible {
    let book: Int
    let chapter: Int
    let verse: Int

    var bookInfo: Book? { Books.book(id: book) }

    var description: String {
        "\(bookInfo?.name ?? "Book \(book)") \(chapter):\(verse)"
    }
}
