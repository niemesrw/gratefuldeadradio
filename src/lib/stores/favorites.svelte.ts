import type { FavoriteItem } from '$lib/types';
import { loadFromStorage, saveToStorage } from '$lib/utils/localStorage';

const STORAGE_KEY = 'gd-radio-favorites';

class FavoritesStore {
  items = $state<FavoriteItem[]>(loadFromStorage(STORAGE_KEY, []));

  get count() {
    return this.items.length;
  }

  add(item: Omit<FavoriteItem, 'id' | 'addedAt'>) {
    const newItem: FavoriteItem = {
      ...item,
      id: crypto.randomUUID(),
      addedAt: Date.now()
    };
    this.items = [newItem, ...this.items];
    this.persist();
  }

  remove(id: string) {
    this.items = this.items.filter(item => item.id !== id);
    this.persist();
  }

  isFavorite(showIdentifier: string, trackName?: string): boolean {
    return this.items.some(item =>
      item.showIdentifier === showIdentifier &&
      item.trackName === trackName
    );
  }

  findFavorite(showIdentifier: string, trackName?: string): FavoriteItem | undefined {
    return this.items.find(item =>
      item.showIdentifier === showIdentifier &&
      item.trackName === trackName
    );
  }

  private persist() {
    saveToStorage(STORAGE_KEY, this.items);
  }
}

export const favorites = new FavoritesStore();
