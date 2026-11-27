import { MIN_EMBED_SIZE } from '@/lib/player-queue';

/** Shared full-player geometry so `/player` chrome and `YoutubePlayerHost` stay aligned. */

export function coverSecondaryEmbedSize(windowWidth: number): number {
  return Math.max(MIN_EMBED_SIZE, Math.min(windowWidth - 48, 220));
}

export function videoPrimaryEmbedWidth(windowWidth: number): number {
  return Math.max(
    MIN_EMBED_SIZE,
    Math.min(windowWidth - 48, Math.round(windowWidth * 0.92)),
  );
}

export function videoPrimaryEmbedHeight(
  windowWidth: number,
  windowHeight: number,
): number {
  const width = videoPrimaryEmbedWidth(windowWidth);
  return Math.max(
    MIN_EMBED_SIZE,
    Math.min(width, Math.round(windowHeight * 0.36)),
  );
}

/** Dominant square cover art size (web ≈ max 46dvh). */
export function coverArtSize(windowWidth: number, windowHeight: number): number {
  return Math.min(windowWidth - 40, Math.round(windowHeight * 0.42), 380);
}

/** Bottom padding so the legal secondary IFrame never covers chrome. */
export function coverModeBottomReserve(windowWidth: number): number {
  return coverSecondaryEmbedSize(windowWidth) + 36;
}
