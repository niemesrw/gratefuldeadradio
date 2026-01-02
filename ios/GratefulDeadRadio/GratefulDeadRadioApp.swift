import SwiftUI

@main
struct GratefulDeadRadioApp: App {
    @StateObject private var audioPlayer = AudioPlayerService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(audioPlayer)
                .preferredColorScheme(.dark)
        }
    }
}
