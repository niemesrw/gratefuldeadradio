<script lang="ts">
  import { playerState } from '$lib/stores/playerState.svelte';
  import ShowInfo from './ShowInfo.svelte';
  import Controls from './Controls.svelte';
  import ProgressBar from './ProgressBar.svelte';
  import ModeToggle from './ModeToggle.svelte';
  import YearFilter from './YearFilter.svelte';
  import LoadingSpinner from './LoadingSpinner.svelte';
  import DancingBear from './DancingBear.svelte';
  import ShowNotes from './ShowNotes.svelte';
  import Visualizer from './Visualizer.svelte';
  import { audioPlayer } from '$lib/services/audioPlayer.svelte';
</script>

<div class="player">
  <ModeToggle />

  <YearFilter />

  <DancingBear />

  {#if playerState.status === 'loading' && !playerState.hasTrack}
    <LoadingSpinner />
  {:else if playerState.error}
    <div class="error">
      <p class="error-message">{playerState.error}</p>
      <button class="retry-btn" onclick={() => audioPlayer.playRandom()}>
        Try Again
      </button>
    </div>
  {:else}
    <ShowInfo />
  {/if}

  <Visualizer />

  <ProgressBar />

  <Controls />

  <ShowNotes />
</div>

<style>
  .player {
    width: 100%;
    max-width: 500px;
    padding: 2rem;
    background: var(--color-surface);
    border-radius: var(--border-radius-lg);
    backdrop-filter: blur(10px);
    border: 1px solid var(--color-border);
  }

  .error {
    text-align: center;
    padding: 2rem;
    min-height: 180px;
    display: flex;
    flex-direction: column;
    justify-content: center;
    align-items: center;
    gap: 1rem;
  }

  .error-message {
    color: var(--color-error);
    font-size: 0.95rem;
  }

  .retry-btn {
    padding: 0.5rem 1.5rem;
    background: var(--color-primary);
    color: white;
    border-radius: 2rem;
    font-size: 0.9rem;
    transition: background var(--transition-normal);
  }

  .retry-btn:hover {
    background: var(--color-primary-hover);
  }

  @media (max-width: 480px) {
    .player {
      padding: 1.5rem;
      border-radius: var(--border-radius);
    }
  }
</style>
