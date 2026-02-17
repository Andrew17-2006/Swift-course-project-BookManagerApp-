import SwiftUI

@MainActor
class BookSearchViewModel: ObservableObject {
    @Published var searchQuery = ""
    @Published var books: [Book] = []
    @Published var savedBooks: [SavedBook] = []
    @Published var isLoading = false
    @Published var showCamera = false
    @Published var selectedBookForNote: UUID?
    
    private var currentPage = 0
    
    init() {
        loadSavedBooks()
    }
    
    // Пошук книг
    func searchBooks() async {
        guard !searchQuery.isEmpty else { return }
        isLoading = true
        currentPage = 0
        
        do {
            books = try await NetworkService.shared.searchBooks(query: searchQuery, startIndex: 0)
        } catch {
            print("Помилка пошуку: \(error)")
        }
        
        isLoading = false
    }
    
    // Пагінація
    func loadMoreBooks() async {
        currentPage += 20
        
        do {
            let newBooks = try await NetworkService.shared.searchBooks(query: searchQuery, startIndex: currentPage)
            books.append(contentsOf: newBooks)
        } catch {
            print("Помилка завантаження: \(error)")
        }
    }
    
    // Додати до списку читання
    func addToReadingList(book: Book) {
        // Завантажити обкладинку
        Task {
            var coverData: Data? = nil
            if let urlString = book.volumeInfo.imageLinks?.thumbnail,
               let url = URL(string: urlString.replacingOccurrences(of: "http:", with: "https:")) {
                coverData = try? await URLSession.shared.data(from: url).0
            }
            
            let saved = SavedBook(
                id: UUID(),
                bookId: book.id,
                title: book.volumeInfo.title,
                authors: book.volumeInfo.authors?.joined(separator: ", ") ?? "Невідомий автор",
                coverData: coverData,
                noteImageData: nil
            )
            
            savedBooks.append(saved)
            saveBooksToStorage()
        }
    }
    
    // Видалити зі списку
    func removeFromReadingList(id: UUID) {
        savedBooks.removeAll { $0.id == id }
        saveBooksToStorage()
    }
    
    // Додати фото-нотатку
    func addNoteImage(bookId: UUID, image: UIImage) {
        if let index = savedBooks.firstIndex(where: { $0.id == bookId }) {
            let book = savedBooks[index]
            let newBook = SavedBook(
                id: book.id,
                bookId: book.bookId,
                title: book.title,
                authors: book.authors,
                coverData: book.coverData,
                noteImageData: image.jpegData(compressionQuality: 0.8)
            )
            savedBooks[index] = newBook
            saveBooksToStorage()
        }
    }
    
    // Збереження
    private func saveBooksToStorage() {
        if let encoded = try? JSONEncoder().encode(savedBooks) {
            UserDefaults.standard.set(encoded, forKey: "savedBooks")
        }
    }
    
    // Завантаження
    private func loadSavedBooks() {
        if let data = UserDefaults.standard.data(forKey: "savedBooks"),
           let decoded = try? JSONDecoder().decode([SavedBook].self, from: data) {
            savedBooks = decoded
        }
    }
}
