import SwiftUI

struct ControlsView: View {
    @EnvironmentObject var audioPlayer: AudioPlayerService

    var body: some View {
        HStack(spacing: 40) {
            // Skip back (for future use)
            Button {
                // Could implement previous track
            } label: {
                Image(systemName: "backward.fill")
                    .font(.title2)
            }
            .foregroundColor(.white.opacity(0.5))
            .disabled(true)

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
    }
}
