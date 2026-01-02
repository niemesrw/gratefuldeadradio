<script lang="ts">
  import { filters } from '$lib/stores/filters.svelte';

  const years = Array.from({ length: 31 }, (_, i) => 1965 + i);
</script>

<div class="year-filter">
  <label>
    <span class="label-text">From</span>
    <select
      value={filters.yearStart}
      onchange={(e) => filters.setYearRange(
        parseInt(e.currentTarget.value),
        filters.yearEnd
      )}
    >
      {#each years as year}
        <option value={year} disabled={year > filters.yearEnd}>{year}</option>
      {/each}
    </select>
  </label>

  <span class="separator">to</span>

  <label>
    <span class="label-text">To</span>
    <select
      value={filters.yearEnd}
      onchange={(e) => filters.setYearRange(
        filters.yearStart,
        parseInt(e.currentTarget.value)
      )}
    >
      {#each years as year}
        <option value={year} disabled={year < filters.yearStart}>{year}</option>
      {/each}
    </select>
  </label>
</div>

<style>
  .year-filter {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 0.75rem;
    margin-bottom: 1.5rem;
  }

  label {
    display: flex;
    align-items: center;
    gap: 0.5rem;
  }

  .label-text {
    font-size: 0.85rem;
    color: var(--color-text-muted);
  }

  select {
    padding: 0.4rem 0.75rem;
    border-radius: 0.25rem;
    border: 1px solid var(--color-border);
    background: var(--color-surface);
    color: white;
    font-size: 0.9rem;
  }

  select:focus {
    outline: none;
    border-color: var(--color-primary);
  }

  .separator {
    color: var(--color-text-dim);
  }
</style>
