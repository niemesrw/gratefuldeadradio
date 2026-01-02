import { playerState } from '$lib/stores/playerState.svelte';
import { history } from '$lib/stores/history.svelte';
import { filters } from '$lib/stores/filters.svelte';
import { getStreamUrl, getRandomShow, getRandomTrack, getShowMetadata } from './archiveApi';
import type { Show, Track } from '$lib/types';

class AudioPlayerService {
  private audio: HTMLAudioElement | null = null;

  constructor() {
    if (typeof window !== 'undefined') {
      this.audio = new Audio();
      this.audio.crossOrigin = 'anonymous'; // Required for Web Audio API
      // Add to DOM so visualizer can find it
      this.audio.style.display = 'none';
      document.body.appendChild(this.audio);
      this.setupEventListeners();
    }
  }

  getAudioElement(): HTMLAudioElement | null {
    return this.audio;
  }

  private setupEventListeners() {
    if (!this.audio) return;

    this.audio.addEventListener('loadstart', () => {
      playerState.setStatus('loading');
    });

    this.audio.addEventListener('canplay', () => {
      if (playerState.status === 'loading') {
        this.audio?.play();
      }
    });

    this.audio.addEventListener('playing', () => {
      playerState.setStatus('playing');
    });

    this.audio.addEventListener('pause', () => {
      if (playerState.status !== 'loading') {
        playerState.setStatus('paused');
      }
    });

    this.audio.addEventListener('timeupdate', () => {
      if (this.audio) {
        playerState.updateTime(this.audio.currentTime, this.audio.duration || 0);
      }
    });

    this.audio.addEventListener('ended', () => {
      this.handleTrackEnded();
    });

    this.audio.addEventListener('error', () => {
      playerState.setError('Failed to load audio. Please try again.');
    });

    // Sync volume from playerState
    this.audio.volume = playerState.volume;
  }

  private async handleTrackEnded() {
    const nowPlaying = playerState.nowPlaying;
    const mode = playerState.mode;

    if (!nowPlaying) return;

    if (mode === 'show') {
      // Play next track in show
      const nextIndex = nowPlaying.trackIndex + 1;
      if (nextIndex < nowPlaying.show.tracks.length) {
        await this.playTrack(nowPlaying.show, nextIndex);
      } else {
        // Show ended, get next random show
        await this.playRandom();
      }
    } else {
      // Song mode - get next random song
      await this.playRandom();
    }
  }

  async playRandom() {
    try {
      console.log('[audioPlayer] playRandom called');
      playerState.setStatus('loading');

      const yearStart = filters.yearStart;
      const yearEnd = filters.yearEnd;
      console.log('[audioPlayer] year range:', yearStart, yearEnd);

      if (playerState.mode === 'show') {
        console.log('[audioPlayer] fetching random show...');
        const show = await getRandomShow(yearStart, yearEnd);
        console.log('[audioPlayer] got show:', show.identifier);
        await this.playTrack(show, 0);
      } else {
        console.log('[audioPlayer] fetching random track...');
        const { show, track, trackIndex } = await getRandomTrack(yearStart, yearEnd);
        console.log('[audioPlayer] got track:', track.title, 'from', show.identifier);
        playerState.setNowPlaying(show, track, trackIndex);
        this.loadAndPlay(show.identifier, track.name);
        this.addToHistory(show, track);
      }
    } catch (error) {
      console.error('[audioPlayer] error:', error);
      playerState.setError(error instanceof Error ? error.message : 'Unknown error');
    }
  }

  async playTrack(show: Show, trackIndex: number) {
    const track = show.tracks[trackIndex];
    if (!track) return;

    playerState.setNowPlaying(show, track, trackIndex);
    this.loadAndPlay(show.identifier, track.name);
    this.addToHistory(show, track);
  }

  async playFromFavorite(showIdentifier: string, trackName?: string) {
    try {
      playerState.setStatus('loading');
      const show = await getShowMetadata(showIdentifier);

      if (trackName) {
        // Find the specific track
        const trackIndex = show.tracks.findIndex(t => t.name === trackName);
        if (trackIndex >= 0) {
          await this.playTrack(show, trackIndex);
        } else {
          // Track not found, play first track
          await this.playTrack(show, 0);
        }
      } else {
        // Play full show
        await this.playTrack(show, 0);
      }
    } catch (error) {
      playerState.setError(error instanceof Error ? error.message : 'Unknown error');
    }
  }

  private loadAndPlay(identifier: string, filename: string) {
    if (!this.audio) return;

    const url = getStreamUrl(identifier, filename);
    this.audio.src = url;
    this.audio.load();
  }

  private addToHistory(show: Show, track: Track) {
    history.add({
      showIdentifier: show.identifier,
      trackName: track.name,
      title: track.title,
      date: show.date,
      venue: show.venue
    });
  }

  play() {
    this.audio?.play();
  }

  pause() {
    this.audio?.pause();
  }

  togglePlayPause() {
    if (playerState.isPlaying) {
      this.pause();
    } else if (playerState.hasTrack) {
      this.play();
    } else {
      this.playRandom();
    }
  }

  async skip() {
    const nowPlaying = playerState.nowPlaying;
    const mode = playerState.mode;

    // In show mode, try to skip to next track in same show
    if (mode === 'show' && nowPlaying) {
      const nextIndex = nowPlaying.trackIndex + 1;
      if (nextIndex < nowPlaying.show.tracks.length) {
        await this.playTrack(nowPlaying.show, nextIndex);
        return;
      }
    }

    // Otherwise get a new random item
    await this.playRandom();
  }

  seek(time: number) {
    if (this.audio) {
      this.audio.currentTime = time;
    }
  }

  seekToPercent(percent: number) {
    if (this.audio && this.audio.duration) {
      this.audio.currentTime = this.audio.duration * percent;
    }
  }

  setVolume(volume: number) {
    const clampedVolume = Math.max(0, Math.min(1, volume));
    if (this.audio) {
      this.audio.volume = clampedVolume;
    }
    playerState.setVolume(clampedVolume);
  }
}

export const audioPlayer = new AudioPlayerService();
