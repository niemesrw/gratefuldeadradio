import SwiftUI

struct DancingBearView: View {
    @EnvironmentObject var audioPlayer: AudioPlayerService
    @State private var animationPhase: Double = 0

    let colors: [Color] = [
        Color(hex: "e63946"),
        Color(hex: "f4a261"),
        Color(hex: "e9c46a"),
        Color(hex: "2a9d8f"),
        Color(hex: "264653")
    ]

    var bearColor: Color {
        guard let show = audioPlayer.currentShow else { return colors[0] }
        let hash = abs(show.identifier.hashValue)
        return colors[hash % colors.count]
    }

    var body: some View {
        ZStack {
            // Bear body
            BearShape()
                .fill(bearColor)
                .frame(width: 80, height: 100)
                .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
                .offset(y: audioPlayer.isPlaying ? -8 * sin(animationPhase * 2) : 0)
                .rotationEffect(.degrees(audioPlayer.isPlaying ? 3 * sin(animationPhase * 2) : 0))
        }
        .frame(height: 120)
        .onAppear {
            withAnimation(.linear(duration: 0.5).repeatForever(autoreverses: false)) {
                animationPhase = .pi
            }
        }
    }
}

struct BearShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        // Body
        path.addEllipse(in: CGRect(x: w * 0.15, y: h * 0.35, width: w * 0.6, height: h * 0.55))

        // Head
        path.addEllipse(in: CGRect(x: w * 0.2, y: h * 0.08, width: w * 0.45, height: h * 0.35))

        // Left ear
        path.addEllipse(in: CGRect(x: w * 0.15, y: h * 0.02, width: w * 0.18, height: h * 0.15))

        // Right ear
        path.addEllipse(in: CGRect(x: w * 0.52, y: h * 0.02, width: w * 0.18, height: h * 0.15))

        // Raised arm (left)
        path.addEllipse(in: CGRect(x: w * 0.0, y: h * 0.15, width: w * 0.25, height: h * 0.35))

        // Back arm
        path.addEllipse(in: CGRect(x: w * 0.65, y: h * 0.35, width: w * 0.22, height: h * 0.3))

        // Left leg
        path.addEllipse(in: CGRect(x: w * 0.18, y: h * 0.78, width: w * 0.25, height: h * 0.22))

        // Right leg
        path.addEllipse(in: CGRect(x: w * 0.48, y: h * 0.78, width: w * 0.25, height: h * 0.22))

        return path
    }
}

#Preview {
    ZStack {
        Color(hex: "1a1a2e")
        DancingBearView()
            .environmentObject(AudioPlayerService())
    }
}
