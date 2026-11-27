import { create } from 'zustand';

import {
  listFavorites,
  listPlaylists,
  toggleFavorite,
} from '@/lib/library';
import type { LibraryTrackMeta, PlaylistSummary } from '@/types/library';

type LibraryState = {
  favoriteVideoIds: Set<string>;
  playlists: PlaylistSummary[];
  favoritesLoaded: boolean;
  playlistsLoaded: boolean;
  isBusy: boolean;
  error: string | null;
};

type LibraryActions = {
  refreshFavorites: () => Promise<void>;
  refreshPlaylists: (userId: string) => Promise<void>;
  toggleLike: (
    userId: string,
    meta: LibraryTrackMeta,
  ) => Promise<{ ok: true; liked: boolean } | { ok: false; message: string }>;
  isLiked: (videoId: string) => boolean;
  setPlaylists: (playlists: PlaylistSummary[]) => void;
  reset: () => void;
};

export type LibraryStore = LibraryState & LibraryActions;

const initialState: LibraryState = {
  favoriteVideoIds: new Set(),
  playlists: [],
  favoritesLoaded: false,
  playlistsLoaded: false,
  isBusy: false,
  error: null,
};

export const useLibraryStore = create<LibraryStore>((set, get) => ({
  ...initialState,

  refreshFavorites: async () => {
    const result = await listFavorites();
    if (!result.ok) {
      set({ error: result.message, favoritesLoaded: true });
      return;
    }
    set({
      favoriteVideoIds: new Set(result.data.map((f) => f.video_id)),
      favoritesLoaded: true,
      error: null,
    });
  },

  refreshPlaylists: async (userId) => {
    const result = await listPlaylists(userId);
    if (!result.ok) {
      set({ error: result.message, playlistsLoaded: true });
      return;
    }
    set({
      playlists: result.data,
      playlistsLoaded: true,
      error: null,
    });
  },

  toggleLike: async (userId, meta) => {
    const liked = get().favoriteVideoIds.has(meta.videoId);
    set({ isBusy: true, error: null });
    const result = await toggleFavorite(userId, meta, liked);
    if (!result.ok) {
      set({ isBusy: false, error: result.message });
      return { ok: false, message: result.message };
    }
    set((state) => {
      const next = new Set(state.favoriteVideoIds);
      if (result.data.liked) next.add(meta.videoId);
      else next.delete(meta.videoId);
      return { favoriteVideoIds: next, isBusy: false };
    });
    return { ok: true, liked: result.data.liked };
  },

  isLiked: (videoId) => get().favoriteVideoIds.has(videoId),

  setPlaylists: (playlists) => set({ playlists, playlistsLoaded: true }),

  reset: () => set({ ...initialState, favoriteVideoIds: new Set() }),
}));
