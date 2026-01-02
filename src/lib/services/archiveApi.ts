import type { ArchiveItem, Show, Track } from '$lib/types';

const BASE_URL = 'https://archive.org';
const COLLECTION = 'GratefulDead';

interface SearchResponse {
  response: {
    numFound: number;
    start: number;
    docs: ArchiveItem[];
  };
}

interface MetadataFile {
  name: string;
  title?: string;
  format: string;
  length?: string;
  size?: string;
  track?: string;
  source: string;
}

interface MetadataResponse {
  metadata: {
    identifier: string;
    title: string;
    date: string;
    venue?: string;
    coverage?: string;
    taper?: string;
    source?: string;
  };
  files: MetadataFile[];
}

export class ArchiveApiError extends Error {
  constructor(message: string, public statusCode?: number) {
    super(message);
    this.name = 'ArchiveApiError';
  }
}

/**
 * Search for Grateful Dead shows within a date range
 */
export async function searchShows(
  yearStart: number,
  yearEnd: number,
  rows: number = 100,
  start: number = 0
): Promise<{ items: ArchiveItem[]; total: number }> {
  const dateQuery = `date:[${yearStart}-01-01 TO ${yearEnd}-12-31]`;
  const query = `collection:${COLLECTION} AND ${dateQuery} AND mediatype:etree`;

  const params = new URLSearchParams({
    q: query,
    output: 'json',
    rows: rows.toString(),
    start: start.toString(),
    fl: 'identifier,title,date,coverage,venue,creator,avg_rating,downloads',
    sort: 'downloads desc'
  });

  const url = `${BASE_URL}/advancedsearch.php?${params}`;
  console.log('[archiveApi] searching:', url);

  const response = await fetch(url);
  console.log('[archiveApi] search response status:', response.status);

  if (!response.ok) {
    throw new ArchiveApiError('Failed to search shows', response.status);
  }

  const data: SearchResponse = await response.json();
  console.log('[archiveApi] found', data.response.numFound, 'shows');

  return {
    items: data.response.docs,
    total: data.response.numFound
  };
}

/**
 * Get full metadata for a specific show
 */
export async function getShowMetadata(identifier: string): Promise<Show> {
  const response = await fetch(`${BASE_URL}/metadata/${identifier}`);

  if (!response.ok) {
    throw new ArchiveApiError(`Failed to fetch show: ${identifier}`, response.status);
  }

  const data: MetadataResponse = await response.json();

  // Filter for MP3 files only, sorted by track number
  const mp3Tracks: Track[] = data.files
    .filter((file: MetadataFile) =>
      file.format === 'VBR MP3' &&
      file.source === 'derivative' &&
      file.name.endsWith('.mp3')
    )
    .map((file: MetadataFile) => ({
      name: file.name,
      title: file.title || cleanTrackName(file.name),
      format: file.format,
      length: file.length || '0',
      size: file.size || '0',
      track: file.track
    }))
    .sort((a: Track, b: Track) => {
      const trackA = parseInt(a.track || '0', 10);
      const trackB = parseInt(b.track || '0', 10);
      return trackA - trackB;
    });

  if (mp3Tracks.length === 0) {
    throw new ArchiveApiError(`No playable tracks found for: ${identifier}`);
  }

  return {
    identifier,
    title: data.metadata.title,
    date: data.metadata.date,
    venue: data.metadata.venue || 'Unknown Venue',
    location: data.metadata.coverage || 'Unknown Location',
    taper: data.metadata.taper,
    source: data.metadata.source,
    tracks: mp3Tracks
  };
}

/**
 * Clean up track name from filename
 */
function cleanTrackName(filename: string): string {
  return filename
    .replace(/\.mp3$/i, '')
    .replace(/^gd\d{4}-\d{2}-\d{2}[._]?/i, '')
    .replace(/^d\d+t\d+[._]?/i, '')
    .replace(/[_-]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim() || 'Unknown Track';
}

/**
 * Get the streaming URL for a track
 */
export function getStreamUrl(identifier: string, filename: string): string {
  return `${BASE_URL}/download/${identifier}/${encodeURIComponent(filename)}`;
}

/**
 * Get a random show from the collection
 */
export async function getRandomShow(
  yearStart: number,
  yearEnd: number
): Promise<Show> {
  // First, get total count
  const { total } = await searchShows(yearStart, yearEnd, 1, 0);

  if (total === 0) {
    throw new ArchiveApiError('No shows found for the selected year range');
  }

  // Pick random offset (limit to first 5000 to avoid API issues)
  const maxOffset = Math.min(total, 5000);
  const randomOffset = Math.floor(Math.random() * maxOffset);

  // Fetch that item
  const { items } = await searchShows(yearStart, yearEnd, 1, randomOffset);

  if (items.length === 0) {
    throw new ArchiveApiError('Failed to fetch random show');
  }

  // Get full metadata
  return getShowMetadata(items[0].identifier);
}

/**
 * Get a random track from a random show
 */
export async function getRandomTrack(
  yearStart: number,
  yearEnd: number
): Promise<{ show: Show; track: Track; trackIndex: number }> {
  const show = await getRandomShow(yearStart, yearEnd);
  const trackIndex = Math.floor(Math.random() * show.tracks.length);

  return {
    show,
    track: show.tracks[trackIndex],
    trackIndex
  };
}
