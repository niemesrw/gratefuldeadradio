<script lang="ts">
  import { history } from '$lib/stores/history.svelte';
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

  function formatPlayedAt(timestamp: number): string {
    const now = Date.now();
    const diff = now - timestamp;
    const minutes = Math.floor(diff / 60000);
    const hours = Math.floor(diff / 3600000);
    const days = Math.floor(diff / 86400000);

    if (minutes < 1) return 'Just now';
    if (minutes < 60) return `${minutes}m ago`;
    if (hours < 24) return `${hours}h ago`;
    if (days < 7) return `${days}d ago`;
    return formatDate(new Date(timestamp).toISOString());
  }

  function playFromHistory(entry: typeof history.entries[0]) {
    audioPlayer.playFromFavorite(entry.showIdentifier, entry.trackName);
  }
</script>

<div class="history">
  <div class="header">
    <h3 class="section-title">History ({history.count})</h3>
    {#if history.count > 0}
      <button class="clear-btn" onclick={() => history.clear()}>
        Clear
      </button>
    {/if}
  </div>

  {#if history.entries.length === 0}
    <p class="empty-message">
      No listening history yet. Start playing to see your history here.
    </p>
  {:else}
    <ul class="list">
      {#each history.entries as entry (entry.id)}
        <li class="list-item">
          <button class="item-btn" onclick={() => playFromHistory(entry)}>
            <div class="item-info">
              <span class="item-title">{entry.title}</span>
              <span class="item-meta">{entry.venue} • {formatDate(entry.date)}</span>
            </div>
            <span class="played-at">{formatPlayedAt(entry.playedAt)}</span>
          </button>
        </li>
      {/each}
    </ul>
  {/if}
</div>

<style>
  .history {
    padding: 1rem;
  }

  .header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 1rem;
    padding-bottom: 0.5rem;
    border-bottom: 1px solid var(--color-border);
  }

  .section-title {
    font-size: 1rem;
    font-weight: 600;
    color: var(--color-text);
  }

  .clear-btn {
    font-size: 0.8rem;
    color: var(--color-text-dim);
    padding: 0.25rem 0.5rem;
    border-radius: 0.25rem;
    transition: all var(--transition-fast);
  }

  .clear-btn:hover {
    background: var(--color-error);
    color: white;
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
    background: var(--color-surface);
    border-radius: var(--border-radius);
    transition: background var(--transition-fast);
  }

  .list-item:hover {
    background: var(--color-surface-hover);
  }

  .item-btn {
    width: 100%;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 0.75rem;
    padding: 0.75rem;
    text-align: left;
  }

  .item-info {
    display: flex;
    flex-direction: column;
    min-width: 0;
    flex: 1;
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

  .played-at {
    font-size: 0.7rem;
    color: var(--color-text-dim);
    flex-shrink: 0;
  }
</style>
