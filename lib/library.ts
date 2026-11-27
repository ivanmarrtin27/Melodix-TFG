import { isSupabaseConfigured, supabase } from '@/lib/supabase';
import type {
  FavoriteRow,
  LibraryTrackMeta,
  PlaylistRow,
  PlaylistSummary,
  PlaylistTrackRow,
} from '@/types/library';
import type { Track } from '@/types/track';

export type LibraryResult<T> =
  | { ok: true; data: T }
  | { ok: false; message: string };

function notConfigured<T>(): LibraryResult<T> {
  return {
    ok: false,
    message: 'Supabase no está configurado. Revisa tu fichero .env.',
  };
}

function mapError(message: string, fallback: string): string {
  if (message.toLowerCase().includes('duplicate')) {
    return 'Esta pista ya está en la lista.';
  }
  return fallback;
}

/** Fisher–Yates shuffle (pure; does not mutate input). */
export function shuffleTracks(tracks: Track[]): Track[] {
  const copy = [...tracks];
  for (let i = copy.length - 1; i > 0; i -= 1) {
    const j = Math.floor(Math.random() * (i + 1));
    const tmp = copy[i]!;
    copy[i] = copy[j]!;
    copy[j] = tmp;
  }
  return copy;
}

/** Swap two indices; returns new array or same if invalid. */
export function reorderByIndex<T>(items: T[], from: number, to: number): T[] {
  if (
    from === to ||
    from < 0 ||
    to < 0 ||
    from >= items.length ||
    to >= items.length
  ) {
    return items;
  }
  const next = [...items];
  const [moved] = next.splice(from, 1);
  next.splice(to, 0, moved!);
  return next;
}

// —— Favorites ——

export async function listFavorites(): Promise<LibraryResult<FavoriteRow[]>> {
  if (!isSupabaseConfigured) return notConfigured();
  const { data, error } = await supabase
    .from('favorites')
    .select('*')
    .order('created_at', { ascending: false });
  if (error) {
    return { ok: false, message: 'No se pudieron cargar los favoritos.' };
  }
  return { ok: true, data: data ?? [] };
}

export async function isFavorite(videoId: string): Promise<LibraryResult<boolean>> {
  if (!isSupabaseConfigured) return notConfigured();
  const { data, error } = await supabase
    .from('favorites')
    .select('id')
    .eq('video_id', videoId)
    .maybeSingle();
  if (error) {
    return { ok: false, message: 'No se pudo comprobar el favorito.' };
  }
  return { ok: true, data: !!data };
}

export async function addFavorite(
  userId: string,
  meta: LibraryTrackMeta,
): Promise<LibraryResult<FavoriteRow>> {
  if (!isSupabaseConfigured) return notConfigured();
  const { data, error } = await supabase
    .from('favorites')
    .insert({
      user_id: userId,
      video_id: meta.videoId,
      title: meta.title,
      channel_title: meta.channelTitle,
      thumbnail_url: meta.thumbnailUrl,
    })
    .select('*')
    .single();
  if (error) {
    return {
      ok: false,
      message: mapError(error.message, 'No se pudo guardar el favorito.'),
    };
  }
  return { ok: true, data: data };
}

export async function removeFavorite(
  videoId: string,
): Promise<LibraryResult<true>> {
  if (!isSupabaseConfigured) return notConfigured();
  const { error } = await supabase
    .from('favorites')
    .delete()
    .eq('video_id', videoId);
  if (error) {
    return { ok: false, message: 'No se pudo quitar el favorito.' };
  }
  return { ok: true, data: true };
}

export async function toggleFavorite(
  userId: string,
  meta: LibraryTrackMeta,
  currentlyLiked: boolean,
): Promise<LibraryResult<{ liked: boolean }>> {
  if (currentlyLiked) {
    const res = await removeFavorite(meta.videoId);
    if (!res.ok) return res;
    return { ok: true, data: { liked: false } };
  }
  const res = await addFavorite(userId, meta);
  if (!res.ok) return res;
  return { ok: true, data: { liked: true } };
}

// —— Playlists ——

export async function listPlaylists(
  userId: string,
): Promise<LibraryResult<PlaylistSummary[]>> {
  if (!isSupabaseConfigured) return notConfigured();

  const { data: playlists, error } = await supabase
    .from('playlists')
    .select('*')
    .eq('user_id', userId)
    .order('updated_at', { ascending: false });

  if (error) {
    return { ok: false, message: 'No se pudieron cargar las playlists.' };
  }

  const rows = playlists ?? [];
  if (rows.length === 0) {
    return { ok: true, data: [] };
  }

  const ids = rows.map((p) => p.id);
  const { data: trackRows, error: countError } = await supabase
    .from('playlist_tracks')
    .select('playlist_id')
    .in('playlist_id', ids);

  if (countError) {
    return {
      ok: true,
      data: rows.map((p) => ({ ...p, trackCount: 0 })),
    };
  }

  const counts = new Map<string, number>();
  for (const row of trackRows ?? []) {
    counts.set(row.playlist_id, (counts.get(row.playlist_id) ?? 0) + 1);
  }

  return {
    ok: true,
    data: rows.map((p) => ({
      ...p,
      trackCount: counts.get(p.id) ?? 0,
    })),
  };
}

export async function getPlaylist(
  playlistId: string,
): Promise<LibraryResult<PlaylistRow>> {
  if (!isSupabaseConfigured) return notConfigured();
  const { data, error } = await supabase
    .from('playlists')
    .select('*')
    .eq('id', playlistId)
    .maybeSingle();
  if (error || !data) {
    return { ok: false, message: 'No se encontró la playlist.' };
  }
  return { ok: true, data };
}

export async function createPlaylist(
  userId: string,
  name: string,
): Promise<LibraryResult<PlaylistRow>> {
  if (!isSupabaseConfigured) return notConfigured();
  const trimmed = name.trim();
  if (!trimmed) {
    return { ok: false, message: 'El nombre no puede estar vacío.' };
  }
  const { data, error } = await supabase
    .from('playlists')
    .insert({ user_id: userId, name: trimmed })
    .select('*')
    .single();
  if (error) {
    return { ok: false, message: 'No se pudo crear la playlist.' };
  }
  return { ok: true, data };
}

export async function renamePlaylist(
  playlistId: string,
  name: string,
): Promise<LibraryResult<PlaylistRow>> {
  if (!isSupabaseConfigured) return notConfigured();
  const trimmed = name.trim();
  if (!trimmed) {
    return { ok: false, message: 'El nombre no puede estar vacío.' };
  }
  const { data, error } = await supabase
    .from('playlists')
    .update({ name: trimmed })
    .eq('id', playlistId)
    .select('*')
    .single();
  if (error) {
    return { ok: false, message: 'No se pudo renombrar la playlist.' };
  }
  return { ok: true, data };
}

export async function deletePlaylist(
  playlistId: string,
): Promise<LibraryResult<true>> {
  if (!isSupabaseConfigured) return notConfigured();
  const { error } = await supabase.from('playlists').delete().eq('id', playlistId);
  if (error) {
    return { ok: false, message: 'No se pudo borrar la playlist.' };
  }
  return { ok: true, data: true };
}

// —— Playlist tracks ——

export async function listPlaylistTracks(
  playlistId: string,
): Promise<LibraryResult<PlaylistTrackRow[]>> {
  if (!isSupabaseConfigured) return notConfigured();
  const { data, error } = await supabase
    .from('playlist_tracks')
    .select('*')
    .eq('playlist_id', playlistId)
    .order('position', { ascending: true })
    .order('added_at', { ascending: true });
  if (error) {
    return { ok: false, message: 'No se pudieron cargar las pistas.' };
  }
  return { ok: true, data: data ?? [] };
}

export async function addTrackToPlaylist(
  userId: string,
  playlistId: string,
  meta: LibraryTrackMeta,
): Promise<LibraryResult<PlaylistTrackRow>> {
  if (!isSupabaseConfigured) return notConfigured();

  const { data: existing } = await supabase
    .from('playlist_tracks')
    .select('position')
    .eq('playlist_id', playlistId)
    .order('position', { ascending: false })
    .limit(1);

  const nextPosition =
    existing && existing.length > 0 ? (existing[0]!.position ?? 0) + 1 : 0;

  const { data, error } = await supabase
    .from('playlist_tracks')
    .insert({
      playlist_id: playlistId,
      user_id: userId,
      video_id: meta.videoId,
      title: meta.title,
      channel_title: meta.channelTitle,
      thumbnail_url: meta.thumbnailUrl,
      position: nextPosition,
    })
    .select('*')
    .single();

  if (error) {
    return {
      ok: false,
      message: mapError(error.message, 'No se pudo añadir a la playlist.'),
    };
  }
  return { ok: true, data };
}

export async function removeTrackFromPlaylist(
  trackRowId: string,
): Promise<LibraryResult<true>> {
  if (!isSupabaseConfigured) return notConfigured();
  const { error } = await supabase
    .from('playlist_tracks')
    .delete()
    .eq('id', trackRowId);
  if (error) {
    return { ok: false, message: 'No se pudo quitar la pista.' };
  }
  return { ok: true, data: true };
}

/** Persist a new order; `orderedIds` = playlist_tracks.id in desired sequence. */
export async function reorderPlaylistTracks(
  orderedIds: string[],
): Promise<LibraryResult<true>> {
  if (!isSupabaseConfigured) return notConfigured();
  if (orderedIds.length === 0) return { ok: true, data: true };

  const updates = orderedIds.map((id, position) =>
    supabase.from('playlist_tracks').update({ position }).eq('id', id),
  );
  const results = await Promise.all(updates);
  const failed = results.find((r) => r.error);
  if (failed?.error) {
    return { ok: false, message: 'No se pudo reordenar la playlist.' };
  }
  return { ok: true, data: true };
}
