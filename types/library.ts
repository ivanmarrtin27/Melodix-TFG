import type { Track } from '@/types/track';

/** Cached YouTube metadata stored with favorites / playlist rows. */
export type LibraryTrackMeta = {
  videoId: string;
  title: string;
  channelTitle: string;
  thumbnailUrl: string | null;
};

export type FavoriteRow = {
  id: string;
  user_id: string;
  video_id: string;
  title: string;
  channel_title: string;
  thumbnail_url: string | null;
  created_at: string;
};

export type PlaylistRow = {
  id: string;
  user_id: string;
  name: string;
  created_at: string;
  updated_at: string;
};

export type PlaylistTrackRow = {
  id: string;
  playlist_id: string;
  user_id: string;
  video_id: string;
  title: string;
  channel_title: string;
  thumbnail_url: string | null;
  position: number;
  added_at: string;
};

/** Playlist list item with optional track count for Biblioteca. */
export type PlaylistSummary = PlaylistRow & {
  trackCount: number;
};

export function trackFromLibraryMeta(meta: LibraryTrackMeta): Track {
  return {
    videoId: meta.videoId,
    title: meta.title,
    artist: meta.channelTitle,
    thumbnailUrl: meta.thumbnailUrl ?? undefined,
  };
}

export function libraryMetaFromTrack(track: Track): LibraryTrackMeta {
  return {
    videoId: track.videoId,
    title: track.title,
    channelTitle: track.artist,
    thumbnailUrl: track.thumbnailUrl ?? null,
  };
}

export function trackFromFavorite(row: FavoriteRow): Track {
  return trackFromLibraryMeta({
    videoId: row.video_id,
    title: row.title,
    channelTitle: row.channel_title,
    thumbnailUrl: row.thumbnail_url,
  });
}

export function trackFromPlaylistTrack(row: PlaylistTrackRow): Track {
  return trackFromLibraryMeta({
    videoId: row.video_id,
    title: row.title,
    channelTitle: row.channel_title,
    thumbnailUrl: row.thumbnail_url,
  });
}
