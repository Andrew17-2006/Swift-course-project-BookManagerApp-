import SwiftUI

struct BookDetailView: View {
    let book: Book
    @ObservedObject var viewModel: BookSearchViewModel
    @State private var showAlert = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {
                // Велика обкладинка з тінню
                AsyncImage(url: URL(string: book.volumeInfo.imageLinks?.thumbnail?.replacingOccurrences(of: "http:", with: "https:") ?? "")) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                    case .failure(_):
                        VStack {
                            Image(systemName: "book.closed")
                                .font(.system(size: 80))
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 300)
                    case .empty:
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .frame(height: 300)
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 350)
                .background(Color(.systemGray6))
                .cornerRadius(15)
                .shadow(color: .black.opacity(0.15), radius: 10, y: 5)
                
                VStack(alignment: .leading, spacing: 15) {
                    // Назва
                    Text(book.volumeInfo.title)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.primary)
                    
                    // Автори
                    if let authors = book.volumeInfo.authors {
                        HStack {
                            Image(systemName: "person.fill")
                                .foregroundColor(.blue)
                            Text(authors.joined(separator: ", "))
                                .font(.title3)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Рейтинг
                    if let rating = book.volumeInfo.averageRating {
                        HStack(spacing: 8) {
                            ForEach(0..<5) { index in
                                Image(systemName: index < Int(rating) ? "star.fill" : "star")
                                    .foregroundColor(.yellow)
                                    .font(.title3)
                            }
                            Text(String(format: "%.1f", rating))
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 5)
                    }
                    
                    Divider()
                        .padding(.vertical, 5)
                    
                    // Опис
                    if let description = book.volumeInfo.description {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "text.alignleft")
                                    .foregroundColor(.blue)
                                Text("Опис")
                                    .font(.headline)
                            }
                            
                            Text(description)
                                .font(.body)
                                .foregroundColor(.primary)
                                .lineSpacing(4)
                        }
                    }
                    
                    // Кнопка додавання
                    Button(action: {
                        viewModel.addToReadingList(book: book)
                        showAlert = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                            Text("Додати до списку читання")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [Color.green, Color.blue],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .shadow(color: .green.opacity(0.3), radius: 8, y: 4)
                    }
                    .padding(.top, 10)
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("✅ Успіх", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Книгу додано до списку читання!")
        }
    }
}
