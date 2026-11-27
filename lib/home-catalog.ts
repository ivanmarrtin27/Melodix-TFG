/**
 * Home catalog loader — urbano español / latino anclado a artistas seed.
 * Hero, Novedades, Mix y Artistas salen del mismo pool (no chart genérico).
 * Top 50: searches trap/reggaeton/urbano + seeds (no chart pop global).
 */

import {
  type DeezerAlbumHit,
  type DeezerArtistHit,
  type DeezerChartTrack,
  searchDeezerAlbums,
  searchDeezerArtist,
  searchDeezerTracks,
} from '@/lib/deezer';
import {
  isOnBrandHomeItem,
  URBAN_SEED_ARTISTS,
  urbanRankScore,
} from '@/lib/home-brand';

export type HomeCatalog = {
  urbanAlbums: DeezerAlbumHit[];
  urbanTracks: DeezerChartTrack[];
  topTracks: DeezerChartTrack[];
  top50Tracks: DeezerChartTrack[];
  artists: DeezerArtistHit[];
  heroAlbum: DeezerAlbumHit | null;
  loadedAt: number;
};

/** Artistas seed + búsquedas de género ES/LATAM (no “latin urban” genérico). */
export const URBAN_ALBUM_QUERIES = [
  ...URBAN_SEED_ARTISTS,
  'urbano español',
  'trap español',
] as const;

export const URBAN_TRACK_QUERIES = [
  'Quevedo',
  'Bad Bunny',
  'Eladio Carrion',
  'Saiko',
  'Feid',
  'Rauw Alejandro',
  'Myke Towers',
  'Mora',
  'Jhayco',
  'Clarent',
  'Don Kbrn',
  'urbano español',
  'trap español',
] as const;

/** Top 50 urbano: géneros trap/reggaeton + artistas seed. */
export const TOP50_URBAN_QUERIES = [
  'reggaeton',
  'trap latino',
  'trap español',
  'urbano',
  ...URBAN_SEED_ARTISTS,
] as const;

function dedupeAlbums(items: DeezerAlbumHit[]): DeezerAlbumHit[] {
  const seen = new Set<string>();
  const out: DeezerAlbumHit[] = [];
  for (const item of items) {
    if (seen.has(item.id)) continue;
    if (!isOnBrandHomeItem(item.title, item.artist)) continue;
    seen.add(item.id);
    out.push(item);
  }
  return out.sort(
    (a, b) =>
      urbanRankScore(a.title, a.artist) - urbanRankScore(b.title, b.artist),
  );
}

function dedupeTracks(items: DeezerChartTrack[]): DeezerChartTrack[] {
  const seen = new Set<string>();
  const out: DeezerChartTrack[] = [];
  for (const item of items) {
    if (seen.has(item.id)) continue;
    if (!isOnBrandHomeItem(item.title, item.artist)) continue;
    seen.add(item.id);
    out.push(item);
  }
  return out.sort(
    (a, b) =>
      urbanRankScore(a.title, a.artist) - urbanRankScore(b.title, b.artist),
  );
}

async function loadUrbanAlbums(
  signal?: AbortSignal,
): Promise<DeezerAlbumHit[]> {
  const batches = await Promise.all(
    URBAN_ALBUM_QUERIES.map((q) => searchDeezerAlbums(q, 4, signal)),
  );
  return dedupeAlbums(batches.flat()).slice(0, 18);
}

async function loadUrbanTracks(
  signal?: AbortSignal,
  limit = 24,
): Promise<DeezerChartTrack[]> {
  const batches = await Promise.all(
    URBAN_TRACK_QUERIES.map((q) => searchDeezerTracks(q, 8, signal)),
  );
  return dedupeTracks(batches.flat()).slice(0, limit);
}

async function loadTop50Tracks(
  signal?: AbortSignal,
): Promise<DeezerChartTrack[]> {
  const batches = await Promise.all(
    TOP50_URBAN_QUERIES.map((q) => searchDeezerTracks(q, 10, signal)),
  );
  return dedupeTracks(batches.flat()).slice(0, 50);
}

async function loadSeedArtists(
  signal?: AbortSignal,
): Promise<DeezerArtistHit[]> {
  const hits = await Promise.all(
    URBAN_SEED_ARTISTS.map((name) => searchDeezerArtist(name, signal)),
  );
  const seen = new Set<string>();
  const out: DeezerArtistHit[] = [];
  for (const hit of hits) {
    if (!hit || seen.has(hit.id)) continue;
    seen.add(hit.id);
    out.push(hit);
  }
  return out.slice(0, 16);
}

export async function fetchHomeCatalog(
  signal?: AbortSignal,
): Promise<HomeCatalog> {
  const [urbanAlbums, urbanTracks, artists, top50Tracks] = await Promise.all([
    loadUrbanAlbums(signal),
    loadUrbanTracks(signal, 24),
    loadSeedArtists(signal),
    loadTop50Tracks(signal),
  ]);

  // Top urbano horizontal = segundo tramo del pool seed (no chart genérico).
  const topTracks =
    urbanTracks.length > 8
      ? urbanTracks.slice(8, 20)
      : urbanTracks.slice(0, 12);

  const heroAlbum =
    urbanAlbums.find((a) => urbanRankScore(a.title, a.artist) === 0) ??
    urbanAlbums[0] ??
    null;

  return {
    urbanAlbums,
    urbanTracks: urbanTracks.slice(0, 16),
    topTracks,
    top50Tracks,
    artists,
    heroAlbum,
    loadedAt: Date.now(),
  };
}

export const EMPTY_HOME_CATALOG: HomeCatalog = {
  urbanAlbums: [],
  urbanTracks: [],
  topTracks: [],
  top50Tracks: [],
  artists: [],
  heroAlbum: null,
  loadedAt: 0,
};
