import AsyncStorage from '@react-native-async-storage/async-storage';
import { create } from 'zustand';

const STORAGE_KEY = '@melodix/search_history';
const MAX_HISTORY = 18;

export type SearchHistoryEntry = {
  id: string;
  query: string;
  title: string;
  subtitle: string;
  searchedAt: string;
  resultCount: number | null;
};

type SearchHistoryState = {
  history: SearchHistoryEntry[];
  hydrated: boolean;
};

type SearchHistoryActions = {
  hydrate: () => Promise<void>;
  addQuery: (query: string, resultCount: number) => void;
  removeQuery: (id: string) => void;
  clearHistory: () => void;
};

export type SearchHistoryStore = SearchHistoryState & SearchHistoryActions;

function normalizeQuery(query: string): string {
  return query.trim().replace(/\s+/g, ' ');
}

function persist(history: SearchHistoryEntry[]) {
  void AsyncStorage.setItem(STORAGE_KEY, JSON.stringify(history));
}

export const useSearchHistoryStore = create<SearchHistoryStore>((set, get) => ({
  history: [],
  hydrated: false,

  hydrate: async () => {
    if (get().hydrated) return;
    try {
      const raw = await AsyncStorage.getItem(STORAGE_KEY);
      if (!raw) {
        set({ hydrated: true, history: [] });
        return;
      }
      const parsed = JSON.parse(raw) as SearchHistoryEntry[];
      if (!Array.isArray(parsed)) {
        set({ hydrated: true, history: [] });
        return;
      }
      set({
        hydrated: true,
        history: parsed.filter((e) => e?.id && e?.query).slice(0, MAX_HISTORY),
      });
    } catch {
      set({ hydrated: true, history: [] });
    }
  },

  addQuery: (query, resultCount) => {
    const normalized = normalizeQuery(query);
    if (normalized.length < 2 || resultCount <= 0) return;

    const entry: SearchHistoryEntry = {
      id: `q-${normalized.toLowerCase()}`,
      query: normalized,
      title: normalized,
      subtitle:
        resultCount === 1
          ? '1 resultado'
          : `${resultCount} resultados`,
      searchedAt: new Date().toISOString(),
      resultCount,
    };

    set((state) => {
      const filtered = state.history.filter((item) => item.id !== entry.id);
      const history = [entry, ...filtered].slice(0, MAX_HISTORY);
      persist(history);
      return { history };
    });
  },

  removeQuery: (id) => {
    set((state) => {
      const history = state.history.filter((item) => item.id !== id);
      persist(history);
      return { history };
    });
  },

  clearHistory: () => {
    persist([]);
    set({ history: [] });
  },
}));
