import { create } from 'zustand';

import {
  canGoNext,
  canGoPrev,
  getCurrentTrack,
  getNextIndex,
  getPrefetchVideoId,
  getPrevIndex,
} from '@/lib/player-queue';
import type {
  PlayerStatus,
  PlayerUiMode,
  PlayerVisualMode,
  Track,
} from '@/types/track';

type PlayerState = {
  queue: Track[];
  currentIndex: number;
  isPlaying: boolean;
  status: PlayerStatus;
  uiMode: PlayerUiMode;
  /** Full `/player` focus: cover art vs YouTube IFrame (default cover). */
  visualMode: PlayerVisualMode;
  /** Bumps when the same videoId must reload (replay). */
  loadToken: number;
  /** Playback position (seconds) from the official IFrame. */
  positionSec: number;
  /** Duration (seconds) from the official IFrame; 0 if unknown. */
  durationSec: number;
};

type PlayerActions = {
  setQueue: (tracks: Track[], startIndex?: number, autoplay?: boolean) => void;
  playTrackAt: (index: number, autoplay?: boolean) => void;
  /** Play a search/library track now; inserts after current if queue already active. */
  playNow: (track: Track) => void;
  /** Append to end of queue without changing the current track. */
  enqueue: (track: Track) => void;
  play: () => void;
  pause: () => void;
  togglePlay: () => void;
  next: () => void;
  prev: () => void;
  setStatus: (status: PlayerStatus) => void;
  setUiMode: (mode: PlayerUiMode) => void;
  setVisualMode: (mode: PlayerVisualMode) => void;
  /** Persist enriched cover (e.g. Deezer) onto a queue item. */
  updateTrackThumbnail: (videoId: string, thumbnailUrl: string) => void;
  setProgress: (positionSec: number, durationSec: number) => void;
  clear: () => void;
};

export type PlayerStore = PlayerState & PlayerActions;

const initialState: PlayerState = {
  queue: [],
  currentIndex: -1,
  isPlaying: false,
  status: 'idle',
  uiMode: 'mini',
  visualMode: 'cover',
  loadToken: 0,
  positionSec: 0,
  durationSec: 0,
};

export const usePlayerStore = create<PlayerStore>((set, get) => ({
  ...initialState,

  setQueue: (tracks, startIndex = 0, autoplay = true) => {
    if (tracks.length === 0) {
      set({ ...initialState });
      return;
    }
    const index = Math.min(Math.max(0, startIndex), tracks.length - 1);
    set((state) => ({
      queue: tracks,
      currentIndex: index,
      isPlaying: autoplay,
      status: autoplay ? 'loading' : 'paused',
      loadToken: state.loadToken + 1,
      positionSec: 0,
      durationSec: 0,
    }));
  },

  playTrackAt: (index, autoplay = true) => {
    const { queue } = get();
    if (index < 0 || index >= queue.length) return;
    set((state) => ({
      currentIndex: index,
      isPlaying: autoplay,
      status: autoplay ? 'loading' : 'paused',
      loadToken: state.loadToken + 1,
      positionSec: 0,
      durationSec: 0,
    }));
  },

  playNow: (track) => {
    const { queue, currentIndex } = get();
    if (queue.length === 0 || currentIndex < 0) {
      get().setQueue([track], 0, true);
      return;
    }
    const existing = queue.findIndex((t) => t.videoId === track.videoId);
    if (existing === currentIndex) {
      set((state) => ({
        isPlaying: true,
        status: 'loading',
        loadToken: state.loadToken + 1,
        positionSec: 0,
        durationSec: 0,
      }));
      return;
    }
    if (existing >= 0) {
      get().playTrackAt(existing, true);
      return;
    }
    const insertAt = currentIndex + 1;
    const nextQueue = [
      ...queue.slice(0, insertAt),
      track,
      ...queue.slice(insertAt),
    ];
    set((state) => ({
      queue: nextQueue,
      currentIndex: insertAt,
      isPlaying: true,
      status: 'loading',
      loadToken: state.loadToken + 1,
      positionSec: 0,
      durationSec: 0,
    }));
  },

  enqueue: (track) => {
    const { queue, currentIndex } = get();
    if (queue.some((t) => t.videoId === track.videoId)) return;
    if (queue.length === 0 || currentIndex < 0) {
      get().setQueue([track], 0, false);
      return;
    }
    set({ queue: [...queue, track] });
  },

  play: () => {
    if (!getCurrentTrack(get().queue, get().currentIndex)) return;
    set({ isPlaying: true });
  },

  pause: () => set({ isPlaying: false, status: 'paused' }),

  togglePlay: () => {
    const { isPlaying, queue, currentIndex } = get();
    if (!getCurrentTrack(queue, currentIndex)) return;
    if (isPlaying) {
      set({ isPlaying: false, status: 'paused' });
    } else {
      set({ isPlaying: true });
    }
  },

  next: () => {
    const { queue, currentIndex } = get();
    const nextIndex = getNextIndex(queue.length, currentIndex);
    if (nextIndex === null) {
      set({ isPlaying: false, status: 'ended' });
      return;
    }
    // Swap videoId only — keep WebView shell; no loadToken bump (faster skip).
    set({
      currentIndex: nextIndex,
      isPlaying: true,
      status: 'loading',
      positionSec: 0,
      durationSec: 0,
    });
  },

  prev: () => {
    const { queue, currentIndex } = get();
    const prevIndex = getPrevIndex(queue.length, currentIndex);
    if (prevIndex === null) return;
    set({
      currentIndex: prevIndex,
      isPlaying: true,
      status: 'loading',
      positionSec: 0,
      durationSec: 0,
    });
  },

  setStatus: (status) => {
    const patch: Partial<PlayerState> = { status };
    if (status === 'playing') patch.isPlaying = true;
    if (status === 'paused') patch.isPlaying = false;
    if (status === 'ended') patch.isPlaying = false;
    set(patch);
  },

  setUiMode: (uiMode) => set({ uiMode }),

  setVisualMode: (visualMode) => set({ visualMode }),

  updateTrackThumbnail: (videoId, thumbnailUrl) => {
    const url = thumbnailUrl.trim();
    if (!url) return;
    set((state) => ({
      queue: state.queue.map((track) =>
        track.videoId === videoId ? { ...track, thumbnailUrl: url } : track,
      ),
    }));
  },

  setProgress: (positionSec, durationSec) => {
    set({
      positionSec: Math.max(0, positionSec),
      durationSec: Math.max(0, durationSec),
    });
  },

  clear: () => set({ ...initialState }),
}));

export function selectProgressRatio(state: PlayerStore): number {
  if (state.durationSec <= 0) return 0;
  return Math.min(1, Math.max(0, state.positionSec / state.durationSec));
}

/* —— Selectors (minimize subscriptions) —— */

export function selectCurrentTrack(state: PlayerStore): Track | null {
  return getCurrentTrack(state.queue, state.currentIndex);
}

export function selectPrefetchVideoId(state: PlayerStore): string | null {
  return getPrefetchVideoId(state.queue, state.currentIndex);
}

export function selectCanNext(state: PlayerStore): boolean {
  return canGoNext(state.queue.length, state.currentIndex);
}

export function selectCanPrev(state: PlayerStore): boolean {
  return canGoPrev(state.queue.length, state.currentIndex);
}

export function selectHasQueue(state: PlayerStore): boolean {
  return state.queue.length > 0 && state.currentIndex >= 0;
}
