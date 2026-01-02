<script lang="ts">
  import { favorites } from '$lib/stores/favorites.svelte';
  import { audioPlayer } from '$lib/services/audioPlayer.svelte';

  function formatDate(dateStr: string): string {
    try {
      const date = new Date(dateStr);
      return date.toLocaleDateString('en-US', {
        month: 'short',
        day: 'numeric',
        year: 'numeric'
      });
    } catch {
      return dateStr;
    }
  }

  function playFavorite(item: typeof favorites.items[0]) {
    audioPlayer.playFromFavorite(item.showIdentifier, item.trackName);
  }
</script>

<div class="favorites">
  <h3 class="section-title">Favorites ({favorites.count})</h3>

  {#if favorites.items.length === 0}
    <p class="empty-message">
      No favorites yet. Click the star while listening to save songs or shows.
    </p>
  {:else}
    <ul class="list">
      {#each favorites.items as item (item.id)}
        <li class="list-item">
          <button class="item-btn" onclick={() => playFavorite(item)}>
            <span class="item-type">{item.type === 'song' ? '♪' : '🎸'}</span>
            <div class="item-info">
              <span class="item-title">{item.title}</span>
              <span class="item-meta">{item.venue} • {formatDate(item.date)}</span>
            </div>
          </button>
          <button
            class="remove-btn"
            onclick={() => favorites.remove(item.id)}
            aria-label="Remove from favorites"
          >
            ×
          </button>
        </li>
      {/each}
    </ul>
  {/if}
</div>

<style>
  .favorites {
    padding: 1rem;
  }

  .section-title {
    font-size: 1rem;
    font-weight: 600;
    color: var(--color-text);
    margin-bottom: 1rem;
    padding-bottom: 0.5rem;
    border-bottom: 1px solid var(--color-border);
  }

  .empty-message {
    color: var(--color-text-dim);
    font-size: 0.9rem;
    text-align: center;
    padding: 2rem 1rem;
  }

  .list {
    list-style: none;
    display: flex;
    flex-direction: column;
    gap: 0.5rem;
  }

  .list-item {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    padding: 0.5rem;
    background: var(--color-surface);
    border-radius: var(--border-radius);
    transition: background var(--transition-fast);
  }

  .list-item:hover {
    background: var(--color-surface-hover);
  }

  .item-btn {
    flex: 1;
    display: flex;
    align-items: center;
    gap: 0.75rem;
    text-align: left;
    min-width: 0;
  }

  .item-type {
    font-size: 1.25rem;
    flex-shrink: 0;
  }

  .item-info {
    display: flex;
    flex-direction: column;
    min-width: 0;
  }

  .item-title {
    font-size: 0.9rem;
    color: var(--color-text);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }

  .item-meta {
    font-size: 0.75rem;
    color: var(--color-text-dim);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }

  .remove-btn {
    width: 28px;
    height: 28px;
    border-radius: 50%;
    font-size: 1.25rem;
    color: var(--color-text-dim);
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all var(--transition-fast);
  }

  .remove-btn:hover {
    background: var(--color-error);
    color: white;
  }
</style>
