import SwiftUI

struct ShowInfoView: View {
    @EnvironmentObject var audioPlayer: AudioPlayerService

    var body: some View {
        VStack(spacing: 8) {
            if audioPlayer.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                Text("Loading...")
                    .foregroundColor(.secondary)
            } else if let error = audioPlayer.error {
                Text(error)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)

                Button("Try Again") {
                    Task { await audioPlayer.playRandom() }
                }
                .buttonStyle(.borderedProminent)
            } else if let track = audioPlayer.currentTrack, let show = audioPlayer.currentShow {
                Text(track.title)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                Text(show.venue)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Text(show.location)
                    .font(.caption)
                    .foregroundColor(.secondary.opacity(0.7))

                Text(show.formattedDate)
                    .font(.caption)
                    .foregroundColor(.secondary.opacity(0.7))

                if audioPlayer.playMode == .show {
                    Text("Track \(audioPlayer.currentTrackIndex + 1) of \(show.tracks.count)")
                        .font(.caption2)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                }
            } else {
                Text("Press play to start listening")
                    .foregroundColor(.secondary)

                Text(audioPlayer.playMode == .song ? "Random songs" : "Full shows")
                    .font(.caption)
                    .foregroundColor(.secondary.opacity(0.7))
            }
        }
        .frame(minHeight: 150)
        .padding()
    }
}
