/**
 * Home / catalog play helpers — resolve YouTube then push into player store.
 * Failures surface as messages; never swap in unrelated demos.
 */

import {
  fetchDeezerAlbumTracks,
  type DeezerAlbumHit,
  type DeezerChartTrack,
} from '@/lib/deezer';
import {
  resolveCatalogQueue,
  resolveTrackByTitleArtist,
  type CatalogPlayItem,
} from '@/lib/resolve-playback';
import { usePlayerStore } from '@/stores/playerStore';

export type PlayCatalogOutcome =
  | { ok: true }
  | { ok: false; message: string };

function toItem(
  row: Pick<DeezerChartTrack, 'title' | 'artist' | 'coverUrl'>,
): CatalogPlayItem {
  return {
    title: row.title,
    artist: row.artist,
    coverUrl: row.coverUrl || undefined,
  };
}

function openPlayerUi() {
  usePlayerStore.getState().setUiMode('mini');
}

export async function playCatalogTrack(
  row: DeezerChartTrack,
): Promise<PlayCatalogOutcome> {
  const resolved = await resolveTrackByTitleArtist(toItem(row));
  if (!resolved.ok) return resolved;

  usePlayerStore.getState().playNow(resolved.track);
  openPlayerUi();
  return { ok: true };
}

export async function playCatalogTracks(
  rows: DeezerChartTrack[],
  startIndex = 0,
): Promise<PlayCatalogOutcome> {
  if (rows.length === 0) {
    return { ok: false, message: 'No hay canciones para reproducir.' };
  }

  const start = Math.min(Math.max(0, startIndex), rows.length - 1);
  const ordered = [...rows.slice(start), ...rows.slice(0, start)];
  const tracks = await resolveCatalogQueue(ordered.map(toItem), 10);

  if (tracks.length === 0) {
    const first = ordered[0]!;
    return {
      ok: false,
      message: `No se encontró «${first.title}» de ${first.artist} en YouTube.`,
    };
  }

  usePlayerStore.getState().setQueue(tracks, 0, true);
  openPlayerUi();
  return { ok: true };
}

export async function playCatalogAlbum(
  album: DeezerAlbumHit,
): Promise<PlayCatalogOutcome> {
  const albumTracks = await fetchDeezerAlbumTracks(album.id);
  const withCover = albumTracks.map((t) => ({
    ...t,
    coverUrl: t.coverUrl || album.coverUrl,
    artist: t.artist === 'Artista' ? album.artist : t.artist,
  }));

  if (withCover.length === 0) {
    // Fall back to searching the album title + artist as a single track query.
    return playCatalogTrack({
      id: album.id,
      title: album.title,
      artist: album.artist,
      coverUrl: album.coverUrl,
    });
  }

  return playCatalogTracks(withCover, 0);
}
