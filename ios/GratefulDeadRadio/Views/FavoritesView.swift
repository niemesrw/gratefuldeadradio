import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var audioPlayer: AudioPlayerService
    @EnvironmentObject var favorites: FavoritesManager
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "1a1a2e").ignoresSafeArea()

                if favorites.favorites.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "heart.slash")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No favorites yet")
                            .foregroundColor(.gray)
                        Text("Tap the heart icon while playing a song to save it")
                            .font(.caption)
                            .foregroundColor(.gray.opacity(0.7))
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    List {
                        ForEach(favorites.favorites) { item in
                            Button {
                                Task {
                                    await playFavorite(item)
                                }
                                dismiss()
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.trackTitle)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Text("\(item.venue) - \(item.date)")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .padding(.vertical, 4)
                            }
                            .listRowBackground(Color(hex: "16213e"))
                        }
                        .onDelete(perform: deleteFavorites)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Favorites")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(Color(hex: "e63946"))
    }

    func playFavorite(_ item: FavoriteItem) async {
        do {
            let show = try await ArchiveAPI.shared.getShowMetadata(identifier: item.showId)
            if let trackIndex = show.tracks.firstIndex(where: { $0.name == item.trackName }) {
                await audioPlayer.playShow(show, trackIndex: trackIndex)
            }
        } catch {
            print("Error playing favorite: \(error)")
        }
    }

    func deleteFavorites(at offsets: IndexSet) {
        for index in offsets {
            let item = favorites.favorites[index]
            favorites.removeFavorite(showId: item.showId, trackName: item.trackName)
        }
    }
}

#Preview {
    FavoritesView()
        .environmentObject(AudioPlayerService())
        .environmentObject(FavoritesManager())
}
