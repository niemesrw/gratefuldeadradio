import SwiftUI

@main
struct GratefulDeadRadioApp: App {
    @StateObject private var audioPlayer = AudioPlayerService()
    @StateObject private var favorites = FavoritesManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(audioPlayer)
                .environmentObject(favorites)
                .preferredColorScheme(.dark)
        }
    }
}
