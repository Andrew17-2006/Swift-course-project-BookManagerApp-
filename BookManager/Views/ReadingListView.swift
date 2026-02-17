import SwiftUI

struct ReadingListView: View {
    @ObservedObject var viewModel: BookSearchViewModel
    @State private var showImagePicker = false
    @State private var selectedBookId: UUID?
    @State private var sourceType: UIImagePickerController.SourceType = .photoLibrary
    
    var body: some View {
        ZStack {
            if viewModel.savedBooks.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "books.vertical")
                        .font(.system(size: 70))
                        .foregroundColor(.gray)
                    Text("Список читання порожній")
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text("Додайте книги зі сторінки пошуку")
                        .foregroundColor(.secondary)
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 15) {
                        ForEach(viewModel.savedBooks) { book in
                            SavedBookCardView(
                                book: book,
                                onAddNote: {
                                    selectedBookId = book.id
                                    showImagePicker = true
                                },
                                onDelete: {
                                    viewModel.removeFromReadingList(id: book.id)
                                }
                            )
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("📖 Список читання")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showImagePicker) {
            ImagePickerView(
                selectedBookId: selectedBookId,
                viewModel: viewModel,
                sourceType: sourceType
            )
        }
    }
}

// Картка збереженої книги
struct SavedBookCardView: View {
    let book: SavedBook
    let onAddNote: () -> Void
    let onDelete: () -> Void
    
    @State private var showDeleteAlert = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(alignment: .top, spacing: 15) {
                // Обкладинка
                if let coverData = book.coverData, let uiImage = UIImage(data: coverData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 70, height: 105)
                        .cornerRadius(10)
                        .shadow(color: .black.opacity(0.2), radius: 5, y: 3)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(.systemGray5))
                        Image(systemName: "book.closed")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                    }
                    .frame(width: 70, height: 105)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(book.title)
                        .font(.headline)
                        .lineLimit(2)
                    
                    Text(book.authors)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    // Кнопки
                    HStack(spacing: 10) {
                        Button(action: onAddNote) {
                            HStack(spacing: 5) {
                                Image(systemName: book.noteImageData == nil ? "camera.fill" : "photo.fill")
                                Text(book.noteImageData == nil ? "Додати фото" : "Змінити фото")
                            }
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                        
                        Button(action: {
                            showDeleteAlert = true
                        }) {
                            Image(systemName: "trash.fill")
                                .font(.caption)
                                .padding(6)
                                .background(Color.red)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                    }
                }
            }
            
            // Фото-нотатка
            if let noteData = book.noteImageData, let noteImage = UIImage(data: noteData) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "photo.fill")
                            .foregroundColor(.blue)
                        Text("Моя нотатка")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                    
                    Image(uiImage: noteImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 250)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.1), radius: 5, y: 3)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
        .alert("Видалити книгу?", isPresented: $showDeleteAlert) {
            Button("Скасувати", role: .cancel) { }
            Button("Видалити", role: .destructive) {
                onDelete()
            }
        } message: {
            Text("Ця дія незворотна")
        }
    }
}

// Вибір фото (камера АБО галерея)
struct ImagePickerView: UIViewControllerRepresentable {
    let selectedBookId: UUID?
    let viewModel: BookSearchViewModel
    let sourceType: UIImagePickerController.SourceType
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        
        // Перевіряємо доступність камери
        if sourceType == .camera && UIImagePickerController.isSourceTypeAvailable(.camera) {
            picker.sourceType = .camera
        } else {
            // Якщо камера недоступна, використовуємо галерею
            picker.sourceType = .photoLibrary
        }
        
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePickerView
        
        init(_ parent: ImagePickerView) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage,
               let bookId = parent.selectedBookId {
                parent.viewModel.addNoteImage(bookId: bookId, image: image)
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
