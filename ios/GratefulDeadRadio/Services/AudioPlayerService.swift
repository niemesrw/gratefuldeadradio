import Foundation
import AVFoundation
import MediaPlayer

@MainActor
class AudioPlayerService: ObservableObject {
    @Published var currentShow: Show?
    @Published var currentTrackIndex: Int = 0
    @Published var isPlaying: Bool = false
    @Published var isLoading: Bool = false
    @Published var error: String?
    @Published var currentTime: Double = 0
    @Published var duration: Double = 0
    @Published var playMode: PlayMode = .song
    @Published var yearStart: Int = 1965
    @Published var yearEnd: Int = 1995

    private var player: AVPlayer?
    private var timeObserver: Any?

    enum PlayMode: String, CaseIterable {
        case song = "Random Song"
        case show = "Full Show"
    }

    var currentTrack: Track? {
        guard let show = currentShow, currentTrackIndex < show.tracks.count else { return nil }
        return show.tracks[currentTrackIndex]
    }

    var progress: Double {
        guard duration > 0 else { return 0 }
        return currentTime / duration
    }

    init() {
        setupAudioSession()
        setupRemoteCommands()
    }

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }

    private func setupRemoteCommands() {
        let commandCenter = MPRemoteCommandCenter.shared()

        commandCenter.playCommand.addTarget { [weak self] _ in
            self?.play()
            return .success
        }

        commandCenter.pauseCommand.addTarget { [weak self] _ in
            self?.pause()
            return .success
        }

        commandCenter.nextTrackCommand.addTarget { [weak self] _ in
            Task { await self?.skip() }
            return .success
        }

        commandCenter.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let event = event as? MPChangePlaybackPositionCommandEvent else { return .commandFailed }
            self?.seek(to: event.positionTime)
            return .success
        }
    }

    private func updateNowPlayingInfo() {
        guard let track = currentTrack, let show = currentShow else { return }

        var nowPlayingInfo: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: "Grateful Dead",
            MPMediaItemPropertyAlbumTitle: "\(show.venue) - \(show.formattedDate)",
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]

        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
    }

    func playRandom() async {
        isLoading = true
        error = nil

        do {
            if playMode == .show {
                let show = try await ArchiveAPI.shared.getRandomShow(yearStart: yearStart, yearEnd: yearEnd)
                await playShow(show, trackIndex: 0)
            } else {
                let show = try await ArchiveAPI.shared.getRandomShow(yearStart: yearStart, yearEnd: yearEnd)
                let randomTrackIndex = Int.random(in: 0..<show.tracks.count)
                await playShow(show, trackIndex: randomTrackIndex)
            }
        } catch {
            self.error = error.localizedDescription
            isLoading = false
        }
    }

    func playShow(_ show: Show, trackIndex: Int) async {
        guard trackIndex < show.tracks.count else { return }

        currentShow = show
        currentTrackIndex = trackIndex
        isLoading = true

        let track = show.tracks[trackIndex]
        let url = ArchiveAPI.shared.getStreamURL(identifier: show.identifier, filename: track.name)

        // Remove old observer
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
            timeObserver = nil
        }

        let playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)

        // Observe time
        timeObserver = player?.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.5, preferredTimescale: 600),
            queue: .main
        ) { [weak self] time in
            Task { @MainActor in
                self?.currentTime = time.seconds
                if let duration = self?.player?.currentItem?.duration.seconds, !duration.isNaN {
                    self?.duration = duration
                }
                self?.updateNowPlayingInfo()
            }
        }

        // Observe when track ends
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: playerItem,
            queue: .main
        ) { [weak self] _ in
            Task { await self?.handleTrackEnded() }
        }

        player?.play()
        isPlaying = true
        isLoading = false
        updateNowPlayingInfo()
    }

    private func handleTrackEnded() async {
        guard let show = currentShow else { return }

        if playMode == .show {
            let nextIndex = currentTrackIndex + 1
            if nextIndex < show.tracks.count {
                await playShow(show, trackIndex: nextIndex)
            } else {
                await playRandom()
            }
        } else {
            await playRandom()
        }
    }

    func play() {
        player?.play()
        isPlaying = true
        updateNowPlayingInfo()
    }

    func pause() {
        player?.pause()
        isPlaying = false
        updateNowPlayingInfo()
    }

    func togglePlayPause() {
        if isPlaying {
            pause()
        } else if currentShow != nil {
            play()
        } else {
            Task { await playRandom() }
        }
    }

    func skip() async {
        if playMode == .show, let show = currentShow {
            let nextIndex = currentTrackIndex + 1
            if nextIndex < show.tracks.count {
                await playShow(show, trackIndex: nextIndex)
                return
            }
        }
        await playRandom()
    }

    func seek(to time: Double) {
        player?.seek(to: CMTime(seconds: time, preferredTimescale: 600))
        currentTime = time
    }

    func seekToProgress(_ progress: Double) {
        let time = progress * duration
        seek(to: time)
    }
}
