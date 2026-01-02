import type { HistoryEntry } from '$lib/types';
import { loadFromStorage, saveToStorage } from '$lib/utils/localStorage';

const STORAGE_KEY = 'gd-radio-history';
const MAX_HISTORY = 100;

class HistoryStore {
  entries = $state<HistoryEntry[]>(loadFromStorage(STORAGE_KEY, []));

  get count() {
    return this.entries.length;
  }

  get recent() {
    return this.entries.slice(0, 20);
  }

  add(entry: Omit<HistoryEntry, 'id' | 'playedAt'>) {
    const newEntry: HistoryEntry = {
      ...entry,
      id: crypto.randomUUID(),
      playedAt: Date.now()
    };

    // Remove duplicate if exists, add to front, limit size
    this.entries = [
      newEntry,
      ...this.entries.filter(e =>
        !(e.showIdentifier === entry.showIdentifier && e.trackName === entry.trackName)
      )
    ].slice(0, MAX_HISTORY);

    this.persist();
  }

  clear() {
    this.entries = [];
    this.persist();
  }

  private persist() {
    saveToStorage(STORAGE_KEY, this.entries);
  }
}

export const history = new HistoryStore();
