<script lang="ts">
</script>

<div class="spinner">
  <div class="spinner-ring"></div>
  <span class="spinner-text">Loading...</span>
</div>

<style>
  .spinner {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    padding: 2rem;
    gap: 1rem;
  }

  .spinner-ring {
    width: 48px;
    height: 48px;
    border: 3px solid var(--color-surface-hover);
    border-top-color: var(--color-primary);
    border-radius: 50%;
    animation: spin 1s linear infinite;
  }

  .spinner-text {
    color: var(--color-text-muted);
    font-size: 0.9rem;
  }

  @keyframes spin {
    to {
      transform: rotate(360deg);
    }
  }
</style>
