<script lang="ts">
  import { playerState } from '$lib/stores/playerState.svelte';
  import { favorites } from '$lib/stores/favorites.svelte';
  import { audioPlayer } from '$lib/services/audioPlayer.svelte';

  function toggleFavorite() {
    const nowPlaying = playerState.nowPlaying;
    const mode = playerState.mode;
    if (!nowPlaying) return;

    const { show, track } = nowPlaying;
    const trackName = mode === 'song' ? track.name : undefined;

    const existingFavorite = favorites.findFavorite(show.identifier, trackName);
    if (existingFavorite) {
      favorites.remove(existingFavorite.id);
    } else {
      favorites.add({
        type: mode === 'song' ? 'song' : 'show',
        showIdentifier: show.identifier,
        trackName,
        title: mode === 'song' ? track.title : show.title,
        date: show.date,
        venue: show.venue
      });
    }
  }

  function getIsFavorited(): boolean {
    const nowPlaying = playerState.nowPlaying;
    const mode = playerState.mode;
    if (!nowPlaying) return false;
    const trackName = mode === 'song' ? nowPlaying.track.name : undefined;
    return favorites.isFavorite(nowPlaying.show.identifier, trackName);
  }
</script>

<div class="controls">
  <button
    class="control-btn favorite"
    class:active={getIsFavorited()}
    onclick={toggleFavorite}
    disabled={!playerState.hasTrack}
    aria-label={getIsFavorited() ? 'Remove from favorites' : 'Add to favorites'}
  >
    {getIsFavorited() ? '★' : '☆'}
  </button>

  <button
    class="control-btn play"
    onclick={() => audioPlayer.togglePlayPause()}
    aria-label={playerState.isPlaying ? 'Pause' : 'Play'}
  >
    {#if playerState.status === 'loading'}
      <span class="loading-dots">...</span>
    {:else if playerState.isPlaying}
      ⏸
    {:else}
      ▶
    {/if}
  </button>

  <button
    class="control-btn skip"
    onclick={() => audioPlayer.skip()}
    disabled={playerState.status === 'loading'}
    aria-label="Skip to next"
  >
    ⏭
  </button>

  <div class="volume">
    <span class="volume-icon">🔊</span>
    <input
      type="range"
      min="0"
      max="1"
      step="0.01"
      value={playerState.volume}
      oninput={(e) => audioPlayer.setVolume(parseFloat(e.currentTarget.value))}
      aria-label="Volume"
    />
  </div>
</div>

<style>
  .controls {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 1rem;
    margin-top: 1.5rem;
  }

  .control-btn {
    width: 48px;
    height: 48px;
    border-radius: 50%;
    background: var(--color-surface-hover);
    color: white;
    font-size: 1.25rem;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all var(--transition-normal);
  }

  .control-btn:hover:not(:disabled) {
    background: rgba(255, 255, 255, 0.2);
    transform: scale(1.05);
  }

  .control-btn:active:not(:disabled) {
    transform: scale(0.95);
  }

  .control-btn.play {
    width: 64px;
    height: 64px;
    font-size: 1.5rem;
    background: var(--color-primary);
  }

  .control-btn.play:hover:not(:disabled) {
    background: var(--color-primary-hover);
  }

  .control-btn.favorite.active {
    color: var(--color-favorite);
  }

  .loading-dots {
    animation: pulse 1s infinite;
  }

  @keyframes pulse {
    0%, 100% { opacity: 1; }
    50% { opacity: 0.5; }
  }

  .volume {
    display: flex;
    align-items: center;
    gap: 0.5rem;
  }

  .volume-icon {
    font-size: 1rem;
  }

  .volume input {
    width: 80px;
  }

  @media (max-width: 480px) {
    .controls {
      flex-wrap: wrap;
      gap: 0.75rem;
    }

    .volume {
      width: 100%;
      justify-content: center;
      margin-top: 0.5rem;
    }

    .volume input {
      width: 120px;
    }
  }
</style>
