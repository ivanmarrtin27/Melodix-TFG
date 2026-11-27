/**
 * Deezer public API helpers — covers / metadata / optional 30s preview only.
 * No full-track audio download. No API key required for basic search.
 */

export type DeezerCoverHit = {
  title: string;
  artist: string;
  coverUrl: string;
  previewUrl?: string;
  deezerTrackId?: number;
  deezerAlbumId?: number;
};

type DeezerTrackJson = {
  id?: number;
  title?: string;
  preview?: string;
  artist?: { name?: string };
  album?: {
    id?: number;
    title?: string;
    cover_medium?: string;
    cover_big?: string;
    cover_xl?: string;
  };
};

type DeezerAlbumJson = {
  id?: number;
  title?: string;
  cover_medium?: string;
  cover_big?: string;
  cover_xl?: string;
  artist?: { name?: string };
};

type DeezerSearchResponse<T> = {
  data?: T[];
};

const DEEZER_API = 'https://api.deezer.com';

function pickCover(album?: DeezerTrackJson['album']): string | null {
  if (!album) return null;
  return album.cover_xl ?? album.cover_big ?? album.cover_medium ?? null;
}

function pickAlbumCover(album: DeezerAlbumJson): string | null {
  return album.cover_xl ?? album.cover_big ?? album.cover_medium ?? null;
}

/** Search a track by free text; returns first hit with a cover CDN URL. */
export async function searchDeezerTrack(
  query: string,
  signal?: AbortSignal,
): Promise<DeezerCoverHit | null> {
  const q = query.trim();
  if (!q) return null;

  const url = `${DEEZER_API}/search?q=${encodeURIComponent(q)}&limit=5`;
  const res = await fetch(url, { signal });
  if (!res.ok) return null;

  const json = (await res.json()) as DeezerSearchResponse<DeezerTrackJson>;
  const hit = json.data?.find((item) => pickCover(item.album));
  if (!hit?.album) return null;

  const coverUrl = pickCover(hit.album);
  if (!coverUrl) return null;

  return {
    title: hit.title?.trim() || q,
    artist: hit.artist?.name?.trim() || 'Artista',
    coverUrl,
    previewUrl: hit.preview || undefined,
    deezerTrackId: hit.id,
    deezerAlbumId: hit.album.id,
  };
}

/** Search albums (good for Home “Novedades” / hero art). */
export async function searchDeezerAlbum(
  query: string,
  signal?: AbortSignal,
): Promise<DeezerCoverHit | null> {
  const q = query.trim();
  if (!q) return null;

  const url = `${DEEZER_API}/search/album?q=${encodeURIComponent(q)}&limit=5`;
  const res = await fetch(url, { signal });
  if (!res.ok) return null;

  const json = (await res.json()) as DeezerSearchResponse<DeezerAlbumJson>;
  const hit = json.data?.find((item) => pickAlbumCover(item));
  if (!hit) return null;

  const coverUrl = pickAlbumCover(hit);
  if (!coverUrl) return null;

  return {
    title: hit.title?.trim() || q,
    artist: hit.artist?.name?.trim() || 'Artista',
    coverUrl,
    deezerAlbumId: hit.id,
  };
}

/** Enrich title+artist with a Deezer cover when available; falls back to null. */
export async function enrichCoverByTitleArtist(
  title: string,
  artist: string,
  signal?: AbortSignal,
): Promise<string | null> {
  const query = `track:"${title}" artist:"${artist}"`;
  const hit =
    (await searchDeezerTrack(query, signal)) ??
    (await searchDeezerTrack(`${artist} ${title}`, signal));
  return hit?.coverUrl ?? null;
}

export type DeezerArtistHit = {
  id: string;
  name: string;
  imageUrl: string;
};

export type DeezerChartTrack = {
  id: string;
  title: string;
  artist: string;
  coverUrl: string;
};

type DeezerArtistJson = {
  id?: number;
  name?: string;
  picture_medium?: string;
  picture_big?: string;
  picture_xl?: string;
};

type DeezerChartResponse<T> = {
  data?: T[];
};

function pickArtistImage(artist: DeezerArtistJson): string | null {
  return artist.picture_xl ?? artist.picture_big ?? artist.picture_medium ?? null;
}

function mapArtistJson(item: DeezerArtistJson): DeezerArtistHit | null {
  const name = item.name?.trim();
  const imageUrl = pickArtistImage(item);
  if (!name || !imageUrl || item.id == null) return null;
  return { id: String(item.id), name, imageUrl };
}

/** Chart artists (covers/metadata only — no audio). */
export async function fetchChartArtists(
  limit = 16,
  signal?: AbortSignal,
): Promise<DeezerArtistHit[]> {
  const url = `${DEEZER_API}/chart/0/artists?limit=${Math.max(1, Math.min(limit, 50))}`;
  const res = await fetch(url, { signal });
  if (!res.ok) return [];

  const json = (await res.json()) as DeezerChartResponse<DeezerArtistJson>;
  const out: DeezerArtistHit[] = [];
  for (const item of json.data ?? []) {
    const mapped = mapArtistJson(item);
    if (mapped) out.push(mapped);
  }
  return out;
}

/** Resolve a single artist by name (seed fallback when chart fails). */
export async function searchDeezerArtist(
  query: string,
  signal?: AbortSignal,
): Promise<DeezerArtistHit | null> {
  const q = query.trim();
  if (!q) return null;

  const url = `${DEEZER_API}/search/artist?q=${encodeURIComponent(q)}&limit=3`;
  const res = await fetch(url, { signal });
  if (!res.ok) return null;

  const json = (await res.json()) as DeezerChartResponse<DeezerArtistJson>;
  for (const item of json.data ?? []) {
    const mapped = mapArtistJson(item);
    if (mapped) return mapped;
  }
  return null;
}

/** Chart tracks for Home “Top canciones” (metadata + cover; play via YouTube resolve). */
export async function fetchChartTracks(
  limit = 10,
  signal?: AbortSignal,
): Promise<DeezerChartTrack[]> {
  const url = `${DEEZER_API}/chart/0/tracks?limit=${Math.max(1, Math.min(limit, 50))}`;
  const res = await fetch(url, { signal });
  if (!res.ok) return [];

  const json = (await res.json()) as DeezerChartResponse<DeezerTrackJson>;
  const out: DeezerChartTrack[] = [];
  for (const item of json.data ?? []) {
    const title = item.title?.trim();
    const artist = item.artist?.name?.trim();
    const coverUrl = pickCover(item.album);
    if (!title || !artist || !coverUrl || item.id == null) continue;
    out.push({
      id: String(item.id),
      title,
      artist,
      coverUrl,
    });
  }
  return out;
}

export type DeezerAlbumHit = {
  id: string;
  title: string;
  artist: string;
  coverUrl: string;
};

function mapAlbumJson(item: DeezerAlbumJson): DeezerAlbumHit | null {
  const title = item.title?.trim();
  const artist = item.artist?.name?.trim();
  const coverUrl = pickAlbumCover(item);
  if (!title || !artist || !coverUrl || item.id == null) return null;
  return { id: String(item.id), title, artist, coverUrl };
}

/** Free-text album search (Home urban novedades). */
export async function searchDeezerAlbums(
  query: string,
  limit = 8,
  signal?: AbortSignal,
): Promise<DeezerAlbumHit[]> {
  const q = query.trim();
  if (!q) return [];

  const url = `${DEEZER_API}/search/album?q=${encodeURIComponent(q)}&limit=${Math.max(1, Math.min(limit, 25))}`;
  const res = await fetch(url, { signal });
  if (!res.ok) return [];

  const json = (await res.json()) as DeezerSearchResponse<DeezerAlbumJson>;
  const out: DeezerAlbumHit[] = [];
  for (const item of json.data ?? []) {
    const mapped = mapAlbumJson(item);
    if (mapped) out.push(mapped);
  }
  return out;
}

/** Free-text track search (urban / genre lists). */
export async function searchDeezerTracks(
  query: string,
  limit = 12,
  signal?: AbortSignal,
): Promise<DeezerChartTrack[]> {
  const q = query.trim();
  if (!q) return [];

  const url = `${DEEZER_API}/search?q=${encodeURIComponent(q)}&limit=${Math.max(1, Math.min(limit, 40))}`;
  const res = await fetch(url, { signal });
  if (!res.ok) return [];

  const json = (await res.json()) as DeezerSearchResponse<DeezerTrackJson>;
  const out: DeezerChartTrack[] = [];
  for (const item of json.data ?? []) {
    const title = item.title?.trim();
    const artist = item.artist?.name?.trim();
    const coverUrl = pickCover(item.album);
    if (!title || !artist || !coverUrl || item.id == null) continue;
    out.push({
      id: String(item.id),
      title,
      artist,
      coverUrl,
    });
  }
  return out;
}

/** Album track list (metadata only — play via YouTube resolve). */
export async function fetchDeezerAlbumTracks(
  albumId: string,
  signal?: AbortSignal,
): Promise<DeezerChartTrack[]> {
  const id = albumId.trim();
  if (!id) return [];

  const url = `${DEEZER_API}/album/${encodeURIComponent(id)}/tracks?limit=40`;
  const res = await fetch(url, { signal });
  if (!res.ok) return [];

  const json = (await res.json()) as DeezerSearchResponse<DeezerTrackJson>;
  const out: DeezerChartTrack[] = [];
  for (const item of json.data ?? []) {
    const title = item.title?.trim();
    const artist = item.artist?.name?.trim() || 'Artista';
    if (!title || item.id == null) continue;
    out.push({
      id: String(item.id),
      title,
      artist,
      coverUrl: '',
    });
  }
  return out;
}
