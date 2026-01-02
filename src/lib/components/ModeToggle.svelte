<script lang="ts">
  import { playerState } from '$lib/stores/playerState.svelte';
  import type { PlayMode } from '$lib/types';

  function setMode(mode: PlayMode) {
    playerState.setMode(mode);
  }
</script>

<div class="mode-toggle">
  <button
    class="mode-btn"
    class:active={playerState.mode === 'song'}
    onclick={() => setMode('song')}
  >
    Random Song
  </button>
  <button
    class="mode-btn"
    class:active={playerState.mode === 'show'}
    onclick={() => setMode('show')}
  >
    Full Show
  </button>
</div>

<style>
  .mode-toggle {
    display: flex;
    gap: 0.5rem;
    justify-content: center;
    margin-bottom: 1.5rem;
  }

  .mode-btn {
    padding: 0.5rem 1rem;
    border: 1px solid var(--color-border);
    background: transparent;
    color: var(--color-text-muted);
    border-radius: 2rem;
    font-size: 0.9rem;
    transition: all var(--transition-normal);
  }

  .mode-btn.active {
    background: var(--color-primary);
    border-color: var(--color-primary);
    color: white;
  }

  .mode-btn:hover:not(.active) {
    border-color: rgba(255, 255, 255, 0.4);
    color: white;
  }
</style>
