import Foundation

class NetworkService {
    static let shared = NetworkService()
    
    func searchBooks(query: String, startIndex: Int = 0) async throws -> [Book] {
        let urlString = "https://www.googleapis.com/books/v1/volumes?q=\(query)&startIndex=\(startIndex)&maxResults=20"
        guard let url = URL(string: urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "") else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(BookSearchResponse.self, from: data)
        return response.items ?? []
    }
}
