class FiltersStore {
  yearStart = $state(1965);
  yearEnd = $state(1995);

  get yearQuery() {
    return `date:[${this.yearStart}-01-01 TO ${this.yearEnd}-12-31]`;
  }

  setYearRange(start: number, end: number) {
    this.yearStart = Math.max(1965, Math.min(start, end));
    this.yearEnd = Math.min(1995, Math.max(start, end));
  }

  reset() {
    this.yearStart = 1965;
    this.yearEnd = 1995;
  }
}

export const filters = new FiltersStore();
