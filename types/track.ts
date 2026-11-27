/** Queue item for the YouTube IFrame player (client-only in F4). */
export type Track = {
  videoId: string;
  title: string;
  artist: string;
  /** Optional art URL; defaults to YouTube hqdefault thumbnail. */
  thumbnailUrl?: string;
};

export type PlayerStatus =
  | 'idle'
  | 'loading'
  | 'playing'
  | 'paused'
  | 'buffering'
  | 'ended'
  | 'error';

export type PlayerUiMode = 'mini' | 'full';

/** Full-player visual focus: dominant cover art vs dominant YouTube IFrame. */
export type PlayerVisualMode = 'cover' | 'video';
