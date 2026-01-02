// Internet Archive search result item
export interface ArchiveItem {
  identifier: string;
  title: string;
  date: string;
  coverage?: string;
  venue?: string;
  creator: string;
  avg_rating?: number;
  downloads?: number;
}

// Individual track from a show
export interface Track {
  name: string;
  title: string;
  format: string;
  length: string;
  size: string;
  track?: string;
}

// Full show metadata
export interface Show {
  identifier: string;
  title: string;
  date: string;
  venue: string;
  location: string;
  taper?: string;
  source?: string;
  tracks: Track[];
}

// Currently playing item
export interface NowPlaying {
  show: Show;
  track: Track;
  trackIndex: number;
}

// Favorite item (can be song or full show)
export interface FavoriteItem {
  id: string;
  type: 'song' | 'show';
  showIdentifier: string;
  trackName?: string;
  title: string;
  date: string;
  venue: string;
  addedAt: number;
}

// History entry
export interface HistoryEntry {
  id: string;
  showIdentifier: string;
  trackName: string;
  title: string;
  date: string;
  venue: string;
  playedAt: number;
}

// Play mode
export type PlayMode = 'song' | 'show';

// Player status
export type PlayerStatus = 'idle' | 'loading' | 'playing' | 'paused' | 'error';
