<script lang="ts">
  import { playerState } from '$lib/stores/playerState.svelte';

  function formatDisplayDate(dateStr: string): string {
    try {
      const date = new Date(dateStr);
      return date.toLocaleDateString('en-US', {
        weekday: 'long',
        year: 'numeric',
        month: 'long',
        day: 'numeric'
      });
    } catch {
      return dateStr;
    }
  }
</script>

<div class="show-info">
  {#if playerState.nowPlaying}
    {@const { show, track } = playerState.nowPlaying}
    <h2 class="song-title">{track.title}</h2>
    <p class="venue">{show.venue}</p>
    <p class="location">{show.location}</p>
    <p class="date">{formatDisplayDate(show.date)}</p>

    {#if playerState.mode === 'show'}
      <p class="track-info">
        Track {playerState.currentTrackIndex + 1} of {show.tracks.length}
      </p>
    {/if}
  {:else}
    <div class="empty-state">
      <p class="empty-title">Press play to start listening</p>
      <p class="hint">
        {playerState.mode === 'song' ? 'Random songs' : 'Full shows'} from the Grateful Dead
      </p>
    </div>
  {/if}
</div>

<style>
  .show-info {
    text-align: center;
    padding: 2rem 0;
    min-height: 180px;
    display: flex;
    flex-direction: column;
    justify-content: center;
  }

  .song-title {
    font-size: 1.5rem;
    font-weight: 600;
    margin-bottom: 0.5rem;
    color: var(--color-text);
    line-height: 1.3;
  }

  .venue {
    font-size: 1.1rem;
    color: var(--color-text-muted);
    margin-bottom: 0.25rem;
  }

  .location {
    font-size: 0.95rem;
    color: var(--color-text-dim);
    margin-bottom: 0.25rem;
  }

  .date {
    font-size: 0.9rem;
    color: var(--color-text-dim);
  }

  .track-info {
    margin-top: 1rem;
    font-size: 0.85rem;
    color: var(--color-text-dim);
    padding: 0.25rem 0.75rem;
    background: var(--color-surface);
    border-radius: 1rem;
    display: inline-block;
    margin-left: auto;
    margin-right: auto;
  }

  .empty-state {
    color: var(--color-text-muted);
  }

  .empty-title {
    font-size: 1.1rem;
    margin-bottom: 0.5rem;
  }

  .hint {
    font-size: 0.85rem;
    color: var(--color-text-dim);
  }
</style>
