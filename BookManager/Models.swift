import Foundation

// Відповідь від API
struct BookSearchResponse: Codable {
    let items: [Book]?
}

// Основна модель книги
struct Book: Identifiable, Codable {
    let id: String
    let volumeInfo: VolumeInfo
}

// Інформація про книгу
struct VolumeInfo: Codable {
    let title: String
    let authors: [String]?
    let description: String?
    let averageRating: Double?
    let imageLinks: ImageLinks?
}

// Посилання на обкладинки
struct ImageLinks: Codable {
    let thumbnail: String?
}

// Для локального збереження
struct SavedBook: Identifiable, Codable {
    var id: UUID = UUID()
    let bookId: String
    let title: String
    let authors: String
    let coverData: Data?
    let noteImageData: Data?
}
