<script lang="ts">
  import { playerState } from '$lib/stores/playerState.svelte';
  import { audioPlayer } from '$lib/services/audioPlayer.svelte';
  import { formatTime } from '$lib/utils/formatTime';

  function handleSeek(e: MouseEvent) {
    const target = e.currentTarget as HTMLElement;
    const rect = target.getBoundingClientRect();
    const percent = (e.clientX - rect.left) / rect.width;
    audioPlayer.seekToPercent(Math.max(0, Math.min(1, percent)));
  }

  function handleKeyDown(e: KeyboardEvent) {
    if (e.key === 'ArrowLeft') {
      audioPlayer.seek(Math.max(0, playerState.currentTime - 10));
    } else if (e.key === 'ArrowRight') {
      audioPlayer.seek(Math.min(playerState.duration, playerState.currentTime + 10));
    }
  }
</script>

<div class="progress-container">
  <span class="time">{formatTime(playerState.currentTime)}</span>

  <div
    class="progress-bar"
    onclick={handleSeek}
    onkeydown={handleKeyDown}
    role="slider"
    aria-valuenow={playerState.currentTime}
    aria-valuemin={0}
    aria-valuemax={playerState.duration}
    aria-label="Seek"
    tabindex="0"
  >
    <div
      class="progress-fill"
      style="width: {playerState.progress * 100}%"
    ></div>
  </div>

  <span class="time">{formatTime(playerState.duration)}</span>
</div>

<style>
  .progress-container {
    display: flex;
    align-items: center;
    gap: 0.75rem;
  }

  .time {
    font-size: 0.8rem;
    color: var(--color-text-dim);
    min-width: 45px;
    font-variant-numeric: tabular-nums;
  }

  .time:first-child {
    text-align: right;
  }

  .progress-bar {
    flex: 1;
    height: 6px;
    background: var(--color-surface-hover);
    border-radius: 3px;
    cursor: pointer;
    position: relative;
    transition: height var(--transition-fast);
  }

  .progress-bar:hover {
    height: 8px;
  }

  .progress-bar:focus {
    outline: none;
  }

  .progress-bar:focus-visible {
    box-shadow: 0 0 0 2px var(--color-primary);
  }

  .progress-fill {
    height: 100%;
    background: var(--color-primary);
    border-radius: 3px;
    transition: width 0.1s linear;
    position: relative;
  }

  .progress-bar:hover .progress-fill {
    background: var(--color-primary-hover);
  }

  .progress-fill::after {
    content: '';
    position: absolute;
    right: -6px;
    top: 50%;
    transform: translateY(-50%);
    width: 12px;
    height: 12px;
    background: white;
    border-radius: 50%;
    opacity: 0;
    transition: opacity var(--transition-fast);
  }

  .progress-bar:hover .progress-fill::after {
    opacity: 1;
  }
</style>
