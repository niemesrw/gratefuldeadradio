<script lang="ts">
  import { playerState } from '$lib/stores/playerState.svelte';

  let expanded = $state(false);

  function getArchiveUrl(identifier: string): string {
    return `https://archive.org/details/${identifier}`;
  }
</script>

{#if playerState.nowPlaying}
  {@const { show } = playerState.nowPlaying}
  <div class="show-notes">
    <button
      class="toggle-btn"
      onclick={() => expanded = !expanded}
      aria-expanded={expanded}
    >
      <span class="toggle-icon">{expanded ? '▼' : '▶'}</span>
      Show Notes
    </button>

    {#if expanded}
      <div class="notes-content">
        <dl class="details-list">
          {#if show.source}
            <div class="detail-item">
              <dt>Source</dt>
              <dd>{show.source}</dd>
            </div>
          {/if}

          {#if show.taper}
            <div class="detail-item">
              <dt>Taper</dt>
              <dd>{show.taper}</dd>
            </div>
          {/if}

          <div class="detail-item">
            <dt>Tracks</dt>
            <dd>{show.tracks.length} songs</dd>
          </div>

          <div class="detail-item">
            <dt>Archive ID</dt>
            <dd class="monospace">{show.identifier}</dd>
          </div>
        </dl>

        {#if playerState.mode === 'show' && show.tracks.length > 1}
          <div class="setlist">
            <h4 class="setlist-title">Setlist</h4>
            <ol class="track-list">
              {#each show.tracks as track, i}
                <li
                  class="track-item"
                  class:current={i === playerState.currentTrackIndex}
                >
                  {track.title}
                </li>
              {/each}
            </ol>
          </div>
        {/if}

        <a
          href={getArchiveUrl(show.identifier)}
          target="_blank"
          rel="noopener noreferrer"
          class="archive-link"
        >
          View on Internet Archive →
        </a>
      </div>
    {/if}
  </div>
{/if}

<style>
  .show-notes {
    margin-top: 1rem;
    border-top: 1px solid var(--color-border);
    padding-top: 1rem;
  }

  .toggle-btn {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    font-size: 0.85rem;
    color: var(--color-text-muted);
    padding: 0.25rem 0;
    transition: color var(--transition-fast);
  }

  .toggle-btn:hover {
    color: var(--color-text);
  }

  .toggle-icon {
    font-size: 0.7rem;
  }

  .notes-content {
    margin-top: 0.75rem;
    padding: 1rem;
    background: rgba(0, 0, 0, 0.2);
    border-radius: var(--border-radius);
    animation: slideDown 0.2s ease;
  }

  @keyframes slideDown {
    from {
      opacity: 0;
      transform: translateY(-10px);
    }
    to {
      opacity: 1;
      transform: translateY(0);
    }
  }

  .details-list {
    display: grid;
    gap: 0.5rem;
  }

  .detail-item {
    display: flex;
    gap: 0.5rem;
    font-size: 0.8rem;
  }

  dt {
    color: var(--color-text-dim);
    min-width: 70px;
  }

  dd {
    color: var(--color-text-muted);
    margin: 0;
  }

  .monospace {
    font-family: monospace;
    font-size: 0.75rem;
  }

  .setlist {
    margin-top: 1rem;
    padding-top: 1rem;
    border-top: 1px solid var(--color-border);
  }

  .setlist-title {
    font-size: 0.8rem;
    color: var(--color-text-muted);
    margin-bottom: 0.5rem;
    font-weight: 500;
  }

  .track-list {
    margin: 0;
    padding-left: 1.5rem;
    max-height: 150px;
    overflow-y: auto;
  }

  .track-item {
    font-size: 0.75rem;
    color: var(--color-text-dim);
    padding: 0.15rem 0;
  }

  .track-item.current {
    color: var(--color-primary);
    font-weight: 500;
  }

  .archive-link {
    display: inline-block;
    margin-top: 1rem;
    font-size: 0.8rem;
    color: var(--color-primary);
    text-decoration: none;
    transition: color var(--transition-fast);
  }

  .archive-link:hover {
    color: var(--color-primary-hover);
    text-decoration: underline;
  }
</style>
