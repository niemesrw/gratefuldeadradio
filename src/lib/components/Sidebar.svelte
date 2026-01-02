<script lang="ts">
  import Favorites from './Favorites.svelte';
  import History from './History.svelte';
  import Browse from './Browse.svelte';

  interface Props {
    open: boolean;
    onclose: () => void;
  }

  let { open, onclose }: Props = $props();

  let activeTab: 'browse' | 'favorites' | 'history' = $state('browse');

  function handleKeyDown(e: KeyboardEvent) {
    if (e.key === 'Escape') {
      onclose();
    }
  }

  function handleBackdropClick(e: MouseEvent) {
    if (e.target === e.currentTarget) {
      onclose();
    }
  }
</script>

<svelte:window onkeydown={handleKeyDown} />

{#if open}
  <!-- svelte-ignore a11y_click_events_have_key_events a11y_no_static_element_interactions -->
  <div class="backdrop" onclick={handleBackdropClick}>
    <aside class="sidebar">
      <div class="sidebar-header">
        <div class="tabs">
          <button
            class="tab"
            class:active={activeTab === 'browse'}
            onclick={() => activeTab = 'browse'}
          >
            Browse
          </button>
          <button
            class="tab"
            class:active={activeTab === 'favorites'}
            onclick={() => activeTab = 'favorites'}
          >
            Favorites
          </button>
          <button
            class="tab"
            class:active={activeTab === 'history'}
            onclick={() => activeTab = 'history'}
          >
            History
          </button>
        </div>
        <button class="close-btn" onclick={onclose} aria-label="Close sidebar">
          ×
        </button>
      </div>

      <div class="sidebar-content">
        {#if activeTab === 'browse'}
          <Browse />
        {:else if activeTab === 'favorites'}
          <Favorites />
        {:else}
          <History />
        {/if}
      </div>
    </aside>
  </div>
{/if}

<style>
  .backdrop {
    position: fixed;
    inset: 0;
    background: rgba(0, 0, 0, 0.5);
    z-index: 100;
    animation: fadeIn 0.2s ease;
  }

  @keyframes fadeIn {
    from { opacity: 0; }
    to { opacity: 1; }
  }

  .sidebar {
    position: absolute;
    right: 0;
    top: 0;
    bottom: 0;
    width: 100%;
    max-width: 400px;
    background: var(--color-bg);
    border-left: 1px solid var(--color-border);
    display: flex;
    flex-direction: column;
    animation: slideIn 0.2s ease;
  }

  @keyframes slideIn {
    from { transform: translateX(100%); }
    to { transform: translateX(0); }
  }

  .sidebar-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 1rem;
    border-bottom: 1px solid var(--color-border);
  }

  .tabs {
    display: flex;
    gap: 0.5rem;
  }

  .tab {
    padding: 0.4rem 0.75rem;
    font-size: 0.8rem;
    color: var(--color-text-muted);
    border-radius: var(--border-radius);
    transition: all var(--transition-fast);
  }

  .tab:hover {
    color: var(--color-text);
    background: var(--color-surface);
  }

  .tab.active {
    color: var(--color-text);
    background: var(--color-surface-hover);
  }

  .close-btn {
    width: 36px;
    height: 36px;
    font-size: 1.5rem;
    color: var(--color-text-muted);
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all var(--transition-fast);
  }

  .close-btn:hover {
    background: var(--color-surface-hover);
    color: var(--color-text);
  }

  .sidebar-content {
    flex: 1;
    overflow-y: auto;
  }

  @media (max-width: 480px) {
    .sidebar {
      max-width: 100%;
    }
  }
</style>
