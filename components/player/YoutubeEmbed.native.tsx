import { useCallback, useEffect, useRef } from 'react';
import { Text, View } from 'react-native';
import YoutubePlayer, { type YoutubeIframeRef } from 'react-native-youtube-iframe';

import { colors } from '@/constants/theme';
import { MIN_EMBED_SIZE } from '@/lib/player-queue';
import { selectCurrentTrack, usePlayerStore } from '@/stores/playerStore';

type YoutubeEmbedProps = {
  height: number;
  width?: number;
  /** Show a short legal caption under the embed. */
  showCaption?: boolean;
};

/**
 * Official YouTube IFrame Player (Data API + IFrame only).
 *
 * YouTube does NOT offer an official audio-only stream for third-party apps.
 * Melodix keeps this embed visible (≥200×200) and builds a music-first UI
 * around it (cover + controls). No scraping / innertube / yt-dlp / hidden player.
 */
export function YoutubeEmbed({
  height,
  width,
  showCaption = false,
}: YoutubeEmbedProps) {
  const playerRef = useRef<YoutubeIframeRef>(null);
  const track = usePlayerStore(selectCurrentTrack);
  const isPlaying = usePlayerStore((s) => s.isPlaying);
  const loadToken = usePlayerStore((s) => s.loadToken);
  const setStatus = usePlayerStore((s) => s.setStatus);
  const setProgress = usePlayerStore((s) => s.setProgress);
  const next = usePlayerStore((s) => s.next);

  const embedHeight = Math.max(MIN_EMBED_SIZE, height);
  const embedWidth =
    typeof width === 'number' ? Math.max(MIN_EMBED_SIZE, width) : width;

  const onChangeState = useCallback(
    (event: string) => {
      switch (event) {
        case 'playing':
          setStatus('playing');
          break;
        case 'paused':
          setStatus('paused');
          break;
        case 'buffering':
          setStatus('buffering');
          break;
        case 'ended':
          setStatus('ended');
          next();
          break;
        default:
          break;
      }
    },
    [next, setStatus],
  );

  const onReady = useCallback(() => {
    // Nudge Android autoplay after load (IFrame + WebView quirk).
    if (isPlaying) {
      playerRef.current?.seekTo(0, true);
    }
  }, [isPlaying]);

  useEffect(() => {
    if (!track) return;

    let cancelled = false;
    const tick = async () => {
      try {
        const [pos, dur] = await Promise.all([
          playerRef.current?.getCurrentTime(),
          playerRef.current?.getDuration(),
        ]);
        if (cancelled) return;
        if (typeof pos === 'number' && typeof dur === 'number') {
          setProgress(pos, dur);
        }
      } catch {
        // IFrame may not be ready yet.
      }
    };

    void tick();
    const id = setInterval(() => {
      void tick();
    }, 500);
    return () => {
      cancelled = true;
      clearInterval(id);
    };
  }, [track?.videoId, loadToken, isPlaying, setProgress]);

  if (!track) return null;

  return (
    <View className="gap-1.5">
      <View
        style={{
          height: embedHeight,
          width: embedWidth ?? '100%',
          backgroundColor: colors.elevated,
          overflow: 'hidden',
          borderRadius: 12,
          borderCurve: 'continuous',
        }}
        accessibilityLabel={`Reproductor YouTube: ${track.title}`}
      >
        <YoutubePlayer
          // Stable across next/prev (videoId prop updates in-place). loadToken remounts on re-queue.
          key={`melodix-yt-${loadToken}`}
          ref={playerRef}
          height={embedHeight}
          width={typeof embedWidth === 'number' ? embedWidth : undefined}
          videoId={track.videoId}
          play={isPlaying}
          onChangeState={onChangeState}
          onReady={onReady}
          forceAndroidAutoplay
          webViewProps={{
            allowsInlineMediaPlayback: true,
            mediaPlaybackRequiresUserAction: false,
          }}
          initialPlayerParams={{
            controls: true,
            modestbranding: true,
            rel: false,
            preventFullScreen: false,
          }}
        />
      </View>
      {showCaption ? (
        <Text className="font-sans text-xs text-melodix-faint">
          Fuente YouTube (IFrame oficial · sin audio-only)
        </Text>
      ) : null}
    </View>
  );
}
