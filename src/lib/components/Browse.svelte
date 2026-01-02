<script lang="ts">
  import { searchShows } from '$lib/services/archiveApi';
  import { audioPlayer } from '$lib/services/audioPlayer.svelte';
  import { filters } from '$lib/stores/filters.svelte';
  import type { ArchiveItem } from '$lib/types';

  let shows = $state<ArchiveItem[]>([]);
  let loading = $state(false);
  let error = $state<string | null>(null);
  let total = $state(0);
  let page = $state(0);
  const pageSize = 20;

  let searchYear = $state(1977);
  let hasSearched = $state(false);

  async function search() {
    loading = true;
    error = null;
    hasSearched = true;
    page = 0;

    try {
      const result = await searchShows(searchYear, searchYear, pageSize, 0);
      shows = result.items;
      total = result.total;
    } catch (e) {
      error = e instanceof Error ? e.message : 'Failed to load shows';
      shows = [];
    } finally {
      loading = false;
    }
  }

  async function loadMore() {
    if (loading) return;
    loading = true;

    try {
      const nextPage = page + 1;
      const result = await searchShows(searchYear, searchYear, pageSize, nextPage * pageSize);
      // Filter out duplicates
      const existingIds = new Set(shows.map(s => s.identifier));
      const newShows = result.items.filter(s => !existingIds.has(s.identifier));
      shows = [...shows, ...newShows];
      page = nextPage;
    } catch (e) {
      error = e instanceof Error ? e.message : 'Failed to load more';
    } finally {
      loading = false;
    }
  }

  function playShow(item: ArchiveItem) {
    audioPlayer.playFromFavorite(item.identifier);
  }

  function formatDate(dateStr: string): string {
    try {
      const date = new Date(dateStr);
      return date.toLocaleDateString('en-US', {
        weekday: 'short',
        month: 'short',
        day: 'numeric',
        year: 'numeric'
      });
    } catch {
      return dateStr;
    }
  }

  const years = Array.from({ length: 31 }, (_, i) => 1965 + i);
</script>

<div class="browse">
  <h3 class="section-title">Browse Shows</h3>

  <div class="search-controls">
    <label class="year-select">
      <span>Year:</span>
      <select bind:value={searchYear}>
        {#each years as year}
          <option value={year}>{year}</option>
        {/each}
      </select>
    </label>
    <button class="search-btn" onclick={search} disabled={loading}>
      {loading ? 'Loading...' : 'Search'}
    </button>
  </div>

  {#if error}
    <p class="error">{error}</p>
  {/if}

  {#if !hasSearched}
    <p class="hint">Select a year and click Search to browse shows.</p>
  {:else if shows.length === 0 && !loading}
    <p class="empty">No shows found for {searchYear}.</p>
  {:else}
    <div class="results-info">
      Found {total.toLocaleString()} shows from {searchYear}
    </div>

    <ul class="show-list">
      {#each shows as show, i (show.identifier + '-' + i)}
        <li class="show-item">
          <button class="show-btn" onclick={() => playShow(show)}>
            <div class="show-date">{formatDate(show.date)}</div>
            <div class="show-venue">{show.venue || show.coverage || 'Unknown Venue'}</div>
            {#if show.avg_rating}
              <div class="show-rating">{'★'.repeat(Math.round(show.avg_rating))} ({show.avg_rating.toFixed(1)})</div>
            {/if}
          </button>
        </li>
      {/each}
    </ul>

    {#if shows.length < total}
      <button class="load-more-btn" onclick={loadMore} disabled={loading}>
        {loading ? 'Loading...' : `Load More (${shows.length} of ${total})`}
      </button>
    {/if}
  {/if}
</div>

<style>
  .browse {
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

  .search-controls {
    display: flex;
    gap: 0.5rem;
    margin-bottom: 1rem;
  }

  .year-select {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    flex: 1;
  }

  .year-select span {
    font-size: 0.85rem;
    color: var(--color-text-muted);
  }

  .year-select select {
    flex: 1;
    padding: 0.5rem;
    border-radius: var(--border-radius);
    border: 1px solid var(--color-border);
    background: var(--color-surface);
    color: white;
    font-size: 0.9rem;
  }

  .search-btn {
    padding: 0.5rem 1rem;
    background: var(--color-primary);
    color: white;
    border-radius: var(--border-radius);
    font-size: 0.85rem;
    transition: background var(--transition-fast);
  }

  .search-btn:hover:not(:disabled) {
    background: var(--color-primary-hover);
  }

  .search-btn:disabled {
    opacity: 0.6;
  }

  .results-info {
    font-size: 0.8rem;
    color: var(--color-text-dim);
    margin-bottom: 0.75rem;
  }

  .hint, .empty {
    text-align: center;
    color: var(--color-text-dim);
    font-size: 0.9rem;
    padding: 2rem 1rem;
  }

  .error {
    color: var(--color-error);
    font-size: 0.85rem;
    text-align: center;
    padding: 1rem;
  }

  .show-list {
    list-style: none;
    display: flex;
    flex-direction: column;
    gap: 0.5rem;
    max-height: 400px;
    overflow-y: auto;
  }

  .show-item {
    background: var(--color-surface);
    border-radius: var(--border-radius);
    transition: background var(--transition-fast);
  }

  .show-item:hover {
    background: var(--color-surface-hover);
  }

  .show-btn {
    width: 100%;
    padding: 0.75rem;
    text-align: left;
    display: flex;
    flex-direction: column;
    gap: 0.25rem;
  }

  .show-date {
    font-size: 0.9rem;
    color: var(--color-text);
    font-weight: 500;
  }

  .show-venue {
    font-size: 0.8rem;
    color: var(--color-text-muted);
  }

  .show-rating {
    font-size: 0.75rem;
    color: var(--color-favorite);
  }

  .load-more-btn {
    width: 100%;
    padding: 0.75rem;
    margin-top: 0.75rem;
    background: var(--color-surface);
    color: var(--color-text-muted);
    border-radius: var(--border-radius);
    font-size: 0.85rem;
    transition: all var(--transition-fast);
  }

  .load-more-btn:hover:not(:disabled) {
    background: var(--color-surface-hover);
    color: var(--color-text);
  }
</style>
