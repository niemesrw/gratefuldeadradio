import SwiftUI

struct ControlsView: View {
    @EnvironmentObject var audioPlayer: AudioPlayerService
    @EnvironmentObject var favorites: FavoritesManager

    var isFavorite: Bool {
        guard let show = audioPlayer.currentShow, let track = audioPlayer.currentTrack else {
            return false
        }
        return favorites.isFavorite(show: show, track: track)
    }

    var body: some View {
        HStack(spacing: 40) {
            // Favorite button
            Button {
                if let show = audioPlayer.currentShow, let track = audioPlayer.currentTrack {
                    favorites.toggleFavorite(show: show, track: track)
                }
            } label: {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .font(.title2)
            }
            .foregroundColor(isFavorite ? Color(hex: "e63946") : .white)
            .disabled(audioPlayer.currentTrack == nil)

            // Play/Pause
            Button {
                audioPlayer.togglePlayPause()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color(hex: "e63946"))
                        .frame(width: 70, height: 70)

                    if audioPlayer.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: audioPlayer.isPlaying ? "pause.fill" : "play.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .offset(x: audioPlayer.isPlaying ? 0 : 2)
                    }
                }
            }
            .disabled(audioPlayer.isLoading)

            // Skip forward
            Button {
                Task { await audioPlayer.skip() }
            } label: {
                Image(systemName: "forward.fill")
                    .font(.title2)
            }
            .foregroundColor(.white)
            .disabled(audioPlayer.isLoading)
        }
        .padding(.vertical)
    }
}

#Preview {
    ZStack {
        Color(hex: "1a1a2e")
        ControlsView()
            .environmentObject(AudioPlayerService())
            .environmentObject(FavoritesManager())
    }
}
