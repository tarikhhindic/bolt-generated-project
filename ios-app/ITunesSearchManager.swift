import Foundation
import Combine

struct ITunesResult: Codable, Identifiable {
    let trackId: Int
    let trackName: String
    let artistName: String
    let description: String?
    let artworkUrl60: String?
    let artworkUrl100: String?
    let price: Double?
    let formattedPrice: String?
    let trackViewUrl: String?
    let version: String?

    var id: Int { trackId }
}

struct ITunesSearchResponse: Codable {
    let resultCount: Int
    let results: [ITunesResult]
}

class ITunesSearchManager: ObservableObject {
    @Published var searchResults: [ITunesResult] = []
    @Published var isSearching: Bool = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func search(term: String) {
        guard !term.isEmpty else {
            self.searchResults = []
            return
        }

        self.isSearching = true
        self.errorMessage = nil

        // Encode the search term
        guard let encodedTerm = term.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://itunes.apple.com/search?term=\(encodedTerm)&entity=software&media=software&limit=50") else {
            self.errorMessage = "Invalid URL"
            self.isSearching = false
            return
        }

        URLSession.shared.dataTaskPublisher(for: url)
            .map { $0.data }
            .decode(type: ITunesSearchResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isSearching = false
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] response in
                self?.searchResults = response.results
            })
            .store(in: &cancellables)
    }
}
