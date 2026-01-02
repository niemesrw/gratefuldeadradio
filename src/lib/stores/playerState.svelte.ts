import type { NowPlaying, PlayMode, PlayerStatus, Show, Track } from '$lib/types';

class PlayerStateStore {
  nowPlaying = $state<NowPlaying | null>(null);
  status = $state<PlayerStatus>('idle');
  mode = $state<PlayMode>('song');
  volume = $state(0.8);
  currentTime = $state(0);
  duration = $state(0);
  error = $state<string | null>(null);

  get isPlaying() {
    return this.status === 'playing';
  }

  get hasTrack() {
    return this.nowPlaying !== null;
  }

  get progress() {
    return this.duration > 0 ? this.currentTime / this.duration : 0;
  }

  get showTracks() {
    return this.nowPlaying?.show.tracks ?? [];
  }

  get currentTrackIndex() {
    return this.nowPlaying?.trackIndex ?? 0;
  }

  setNowPlaying(show: Show, track: Track, trackIndex: number) {
    this.nowPlaying = { show, track, trackIndex };
    this.error = null;
  }

  setStatus(status: PlayerStatus) {
    this.status = status;
  }

  setMode(mode: PlayMode) {
    this.mode = mode;
  }

  setVolume(volume: number) {
    this.volume = Math.max(0, Math.min(1, volume));
  }

  updateTime(current: number, total: number) {
    this.currentTime = current;
    this.duration = total;
  }

  setError(message: string) {
    this.error = message;
    this.status = 'error';
  }

  reset() {
    this.nowPlaying = null;
    this.status = 'idle';
    this.currentTime = 0;
    this.duration = 0;
    this.error = null;
  }
}

export const playerState = new PlayerStateStore();
