<script lang="ts">
  import Player from '$lib/components/Player.svelte';
  import Sidebar from '$lib/components/Sidebar.svelte';
  import { audioPlayer } from '$lib/services/audioPlayer.svelte';

  let sidebarOpen = $state(false);

  function handleKeyDown(e: KeyboardEvent) {
    // Don't trigger shortcuts when typing in inputs
    if (e.target instanceof HTMLInputElement || e.target instanceof HTMLSelectElement) {
      return;
    }

    switch (e.code) {
      case 'Space':
        e.preventDefault();
        audioPlayer.togglePlayPause();
        break;
      case 'KeyN':
        e.preventDefault();
        audioPlayer.skip();
        break;
      case 'KeyF':
        e.preventDefault();
        sidebarOpen = !sidebarOpen;
        break;
    }
  }
</script>

<svelte:window onkeydown={handleKeyDown} />

<div class="app">
  <header class="header">
    <h1 class="logo">
      <span class="logo-icon">💀</span>
      Grateful Dead Radio
    </h1>
    <button
      class="menu-btn"
      onclick={() => sidebarOpen = true}
      aria-label="Open menu"
    >
      <span class="menu-icon">☰</span>
    </button>
  </header>

  <main class="main">
    <Player />
  </main>

  <footer class="footer">
    <p class="shortcuts">
      <kbd>Space</kbd> Play/Pause
      <span class="separator">•</span>
      <kbd>N</kbd> Next
      <span class="separator">•</span>
      <kbd>F</kbd> Favorites
    </p>
    <p class="credits">
      Music from <a href="https://archive.org/details/GratefulDead" target="_blank" rel="noopener">Internet Archive</a>
    </p>
  </footer>

  <Sidebar open={sidebarOpen} onclose={() => sidebarOpen = false} />
</div>

<style>
  .app {
    min-height: 100vh;
    display: flex;
    flex-direction: column;
    background: var(--color-bg-gradient);
  }

  .header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 1rem 1.5rem;
    border-bottom: 1px solid var(--color-border);
  }

  .logo {
    font-size: 1.25rem;
    font-weight: 600;
    color: var(--color-text);
    display: flex;
    align-items: center;
    gap: 0.5rem;
  }

  .logo-icon {
    font-size: 1.5rem;
  }

  .menu-btn {
    width: 40px;
    height: 40px;
    border-radius: var(--border-radius);
    background: var(--color-surface);
    transition: background var(--transition-fast);
  }

  .menu-btn:hover {
    background: var(--color-surface-hover);
  }

  .menu-icon {
    font-size: 1.25rem;
  }

  .main {
    flex: 1;
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 2rem;
  }

  .footer {
    padding: 1rem 1.5rem;
    border-top: 1px solid var(--color-border);
    text-align: center;
  }

  .shortcuts {
    font-size: 0.8rem;
    color: var(--color-text-dim);
    margin-bottom: 0.5rem;
  }

  kbd {
    display: inline-block;
    padding: 0.15rem 0.4rem;
    background: var(--color-surface);
    border-radius: 0.25rem;
    font-size: 0.75rem;
    font-family: inherit;
  }

  .separator {
    margin: 0 0.5rem;
    opacity: 0.5;
  }

  .credits {
    font-size: 0.75rem;
    color: var(--color-text-dim);
  }

  .credits a {
    color: var(--color-primary);
    text-decoration: none;
  }

  .credits a:hover {
    text-decoration: underline;
  }

  @media (max-width: 480px) {
    .header {
      padding: 0.75rem 1rem;
    }

    .logo {
      font-size: 1.1rem;
    }

    .main {
      padding: 1rem;
    }

    .footer {
      padding: 0.75rem 1rem;
    }

    .shortcuts {
      display: none;
    }
  }
</style>
