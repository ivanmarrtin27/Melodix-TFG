import type { Track } from '@/types/track';

/**
 * YouTube embed policy: viewport at least 200×200 and visible.
 * There is no official YouTube audio-only API for third-party apps —
 * Melodix keeps the IFrame visible and builds a music-first UI around it.
 */
export const MIN_EMBED_SIZE = 200;

/** Mini dock embed height (square-ish strip ≥ policy minimum). */
export const MINI_EMBED_HEIGHT = MIN_EMBED_SIZE;

/** Full-player secondary embed size (music-first: cover dominates; video ≥200). */
export function fullEmbedHeight(width: number): number {
  return Math.max(MIN_EMBED_SIZE, Math.min(240, Math.round(width * 0.55)));
}

export function getCurrentTrack(
  queue: Track[],
  currentIndex: number,
): Track | null {
  if (currentIndex < 0 || currentIndex >= queue.length) return null;
  return queue[currentIndex] ?? null;
}

export function getNextIndex(queueLength: number, currentIndex: number): number | null {
  if (queueLength === 0) return null;
  if (currentIndex < 0 || currentIndex >= queueLength - 1) return null;
  return currentIndex + 1;
}

export function getPrevIndex(queueLength: number, currentIndex: number): number | null {
  if (queueLength === 0) return null;
  if (currentIndex <= 0) return null;
  return currentIndex - 1;
}

/** Prefetch target: next track's videoId while current is active. */
export function getPrefetchVideoId(
  queue: Track[],
  currentIndex: number,
): string | null {
  const next = getNextIndex(queue.length, currentIndex);
  if (next === null) return null;
  return queue[next]?.videoId ?? null;
}

export function canGoNext(queueLength: number, currentIndex: number): boolean {
  return getNextIndex(queueLength, currentIndex) !== null;
}

export function canGoPrev(queueLength: number, currentIndex: number): boolean {
  return getPrevIndex(queueLength, currentIndex) !== null;
}

/** YouTube thumbnail without Data API (oEmbed-style static URL). */
export function youtubeThumbnailUrl(videoId: string): string {
  return `https://i.ytimg.com/vi/${videoId}/hqdefault.jpg`;
}

export function resolveThumbnail(track: Track): string {
  return track.thumbnailUrl ?? youtubeThumbnailUrl(track.videoId);
}
