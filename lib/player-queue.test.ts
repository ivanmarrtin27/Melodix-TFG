import type { Track } from '@/types/track';
import {
  canGoNext,
  canGoPrev,
  fullEmbedHeight,
  getCurrentTrack,
  getNextIndex,
  getPrefetchVideoId,
  getPrevIndex,
  MIN_EMBED_SIZE,
  resolveThumbnail,
  youtubeThumbnailUrl,
} from '@/lib/player-queue';

const tracks: Track[] = [
  { videoId: 'a', title: 'A', artist: 'Artist' },
  { videoId: 'b', title: 'B', artist: 'Artist' },
  { videoId: 'c', title: 'C', artist: 'Artist', thumbnailUrl: 'https://example.com/c.jpg' },
];

describe('queue navigation', () => {
  it('resolves current track and bounds', () => {
    expect(getCurrentTrack(tracks, 1)?.videoId).toBe('b');
    expect(getCurrentTrack(tracks, -1)).toBeNull();
    expect(getCurrentTrack(tracks, 99)).toBeNull();
  });

  it('computes next / prev indices', () => {
    expect(getNextIndex(3, 0)).toBe(1);
    expect(getNextIndex(3, 2)).toBeNull();
    expect(getPrevIndex(3, 2)).toBe(1);
    expect(getPrevIndex(3, 0)).toBeNull();
    expect(getNextIndex(0, 0)).toBeNull();
  });

  it('exposes canGoNext / canGoPrev', () => {
    expect(canGoNext(3, 1)).toBe(true);
    expect(canGoNext(3, 2)).toBe(false);
    expect(canGoPrev(3, 0)).toBe(false);
    expect(canGoPrev(3, 1)).toBe(true);
  });

  it('returns prefetch videoId for the next track', () => {
    expect(getPrefetchVideoId(tracks, 0)).toBe('b');
    expect(getPrefetchVideoId(tracks, 2)).toBeNull();
  });
});

describe('embed helpers', () => {
  it('keeps full embed height ≥ policy minimum', () => {
    expect(fullEmbedHeight(100)).toBe(MIN_EMBED_SIZE);
    expect(fullEmbedHeight(640)).toBe(240);
  });

  it('resolves thumbnails', () => {
    expect(youtubeThumbnailUrl('abc')).toBe(
      'https://i.ytimg.com/vi/abc/hqdefault.jpg',
    );
    expect(resolveThumbnail(tracks[0]!)).toContain('/a/');
    expect(resolveThumbnail(tracks[2]!)).toBe('https://example.com/c.jpg');
  });
});
