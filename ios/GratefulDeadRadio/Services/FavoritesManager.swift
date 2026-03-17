import Foundation

/// Stores favorites locally on device using UserDefaults
/// Data never leaves the device - maximum privacy
@MainActor
class FavoritesManager: ObservableObject {
    @Published private(set) var favorites: [FavoriteItem] = []

    private let key = "gratefuldeadradio.favorites"

    init() {
        loadFavorites()
    }

    private func loadFavorites() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([FavoriteItem].self, from: data) else {
            return
        }
        favorites = decoded
    }

    private func saveFavorites() {
        guard let encoded = try? JSONEncoder().encode(favorites) else { return }
        UserDefaults.standard.set(encoded, forKey: key)
    }

    func isFavorite(showId: String, trackName: String) -> Bool {
        favorites.contains { $0.showId == showId && $0.trackName == trackName }
    }

    func isFavorite(show: Show, track: Track) -> Bool {
        isFavorite(showId: show.identifier, trackName: track.name)
    }

    func toggleFavorite(show: Show, track: Track) {
        if isFavorite(show: show, track: track) {
            removeFavorite(showId: show.identifier, trackName: track.name)
        } else {
            addFavorite(show: show, track: track)
        }
    }

    func addFavorite(show: Show, track: Track) {
        let item = FavoriteItem(
            showId: show.identifier,
            trackName: track.name,
            trackTitle: track.title,
            venue: show.venue,
            date: show.date,
            addedAt: Date()
        )
        favorites.insert(item, at: 0)
        saveFavorites()
    }

    func removeFavorite(showId: String, trackName: String) {
        favorites.removeAll { $0.showId == showId && $0.trackName == trackName }
        saveFavorites()
    }
}

struct FavoriteItem: Codable, Identifiable {
    var id: String { "\(showId)-\(trackName)" }
    let showId: String
    let trackName: String
    let trackTitle: String
    let venue: String
    let date: String
    let addedAt: Date
}
