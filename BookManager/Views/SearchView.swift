import SwiftUI

struct SearchView: View {
    @StateObject private var viewModel = BookSearchViewModel()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Пошукове поле з градієнтом
                VStack(spacing: 15) {
                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        
                        TextField("Назва книги або автор", text: $viewModel.searchQuery)
                            .onSubmit {
                                Task { await viewModel.searchBooks() }
                            }
                        
                        if !viewModel.searchQuery.isEmpty {
                            Button(action: {
                                viewModel.searchQuery = ""
                                viewModel.books = []
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    Button(action: {
                        Task { await viewModel.searchBooks() }
                    }) {
                        HStack {
                            Image(systemName: "books.vertical.fill")
                            Text("Шукати книги")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [Color.blue, Color.purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
                
                // Результати пошуку
                if viewModel.isLoading {
                    Spacer()
                    VStack(spacing: 15) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Шукаємо книги...")
                            .foregroundColor(.gray)
                    }
                    Spacer()
                } else if viewModel.books.isEmpty && !viewModel.searchQuery.isEmpty {
                    Spacer()
                    VStack(spacing: 15) {
                        Image(systemName: "books.vertical")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("Книги не знайдено")
                            .font(.headline)
                            .foregroundColor(.gray)
                        Text("Спробуйте інший запит")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else if viewModel.books.isEmpty {
                    Spacer()
                    VStack(spacing: 15) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        Text("Почніть пошук")
                            .font(.headline)
                        Text("Введіть назву книги або автора")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.books) { book in
                                NavigationLink(destination: BookDetailView(book: book, viewModel: viewModel)) {
                                    BookRowView(book: book)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .onAppear {
                                    if book.id == viewModel.books.last?.id {
                                        Task { await viewModel.loadMoreBooks() }
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("📚 Менеджер книг")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: ReadingListView(viewModel: viewModel)) {
                        HStack(spacing: 5) {
                            Image(systemName: "book.fill")
                            if !viewModel.savedBooks.isEmpty {
                                Text("\(viewModel.savedBooks.count)")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .padding(5)
                                    .background(Color.red)
                                    .foregroundColor(.white)
                                    .clipShape(Circle())
                            }
                        }
                    }
                }
            }
        }
    }
}

// Компонент для відображення книги в списку
struct BookRowView: View {
    let book: Book
    
    var body: some View {
        HStack(spacing: 15) {
            // Обкладинка
            AsyncImage(url: URL(string: book.volumeInfo.imageLinks?.thumbnail?.replacingOccurrences(of: "http:", with: "https:") ?? "")) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure(_):
                    Image(systemName: "book.closed")
                        .font(.largeTitle)
                        .foregroundColor(.gray)
                case .empty:
                    ProgressView()
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 60, height: 90)
            .background(Color(.systemGray5))
            .cornerRadius(8)
            .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 2)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(book.volumeInfo.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                if let authors = book.volumeInfo.authors {
                    Text(authors.joined(separator: ", "))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                if let rating = book.volumeInfo.averageRating {
                    HStack(spacing: 3) {
                        ForEach(0..<5) { index in
                            Image(systemName: index < Int(rating) ? "star.fill" : "star")
                                .font(.caption)
                                .foregroundColor(.yellow)
                        }
                        Text(String(format: "%.1f", rating))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
}
