/**
 * Resolve Deezer catalog metadata → YouTube video via Edge Function.
 * Never falls back to unrelated demo tracks (Bad Bunny → Luis Fonsi, etc.).
 */

import { pickBestSearchMatch } from '@/lib/resolve-match';
import {
  mapSearchResultToTrack,
  searchYoutube,
} from '@/lib/youtube-search';
import type { Track } from '@/types/track';

export type CatalogPlayItem = {
  title: string;
  artist: string;
  coverUrl?: string;
};

export type ResolvePlaybackResult =
  | { ok: true; track: Track }
  | { ok: false; message: string };

/**
 * Search YouTube for exact title + artist. On empty/weak match → error only.
 */
export async function resolveTrackByTitleArtist(
  item: CatalogPlayItem,
): Promise<ResolvePlaybackResult> {
  const title = item.title.trim();
  const artist = item.artist.trim();
  if (!title || !artist) {
    return {
      ok: false,
      message: 'Faltan título o artista para buscar en YouTube.',
    };
  }

  const query = `${title} ${artist}`;
  const result = await searchYoutube(query, 8);

  if (!result.ok) {
    return { ok: false, message: result.message };
  }

  const hit = pickBestSearchMatch(result.data.results, title, artist);
  if (!hit) {
    return {
      ok: false,
      message: `No se encontró «${title}» de ${artist} en YouTube.`,
    };
  }

  const mapped = mapSearchResultToTrack(hit);
  return {
    ok: true,
    track: {
      videoId: mapped.videoId,
      title,
      artist,
      thumbnailUrl: item.coverUrl?.trim() || mapped.thumbnailUrl,
    },
  };
}

/**
 * Resolve a list of catalog items. Skips failures; never substitutes demos.
 * Returns empty array if none resolve (caller should toast).
 */
export async function resolveCatalogQueue(
  items: CatalogPlayItem[],
  max = 12,
): Promise<Track[]> {
  const slice = items.slice(0, Math.max(1, max));
  const settled = await Promise.all(
    slice.map((item) => resolveTrackByTitleArtist(item)),
  );
  const tracks: Track[] = [];
  for (const row of settled) {
    if (row.ok) tracks.push(row.track);
  }
  return tracks;
}
