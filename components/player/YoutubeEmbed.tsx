import { createElement, useEffect, useId, useRef } from 'react';
import { Text, View } from 'react-native';

import { colors } from '@/constants/theme';
import { MIN_EMBED_SIZE } from '@/lib/player-queue';
import { selectCurrentTrack, usePlayerStore } from '@/stores/playerStore';

type YoutubeEmbedProps = {
  height: number;
  width?: number;
  /** Show a short legal caption under the embed. */
  showCaption?: boolean;
};

type YtPlayer = {
  destroy: () => void;
  playVideo: () => void;
  pauseVideo: () => void;
  getCurrentTime: () => number;
  getDuration: () => number;
};

type YtNamespace = {
  Player: new (
    el: string | HTMLElement,
    opts: {
      videoId: string;
      width?: string | number;
      height?: string | number;
      playerVars?: Record<string, number | string>;
      events?: {
        onReady?: () => void;
        onStateChange?: (e: { data: number }) => void;
      };
    },
  ) => YtPlayer;
  PlayerState: {
    ENDED: number;
    PLAYING: number;
    PAUSED: number;
    BUFFERING: number;
  };
};

declare global {
  interface Window {
    YT?: YtNamespace;
    onYouTubeIframeAPIReady?: () => void;
  }
}

let ytApiPromise: Promise<YtNamespace> | null = null;

function loadYoutubeIframeApi(): Promise<YtNamespace> {
  if (typeof window === 'undefined') {
    return Promise.reject(new Error('no-window'));
  }
  if (window.YT?.Player) {
    return Promise.resolve(window.YT);
  }
  if (ytApiPromise) return ytApiPromise;

  ytApiPromise = new Promise((resolve, reject) => {
    const prev = window.onYouTubeIframeAPIReady;
    window.onYouTubeIframeAPIReady = () => {
      prev?.();
      if (window.YT?.Player) {
        resolve(window.YT);
      } else {
        reject(new Error('YT API missing'));
      }
    };

    if (!document.getElementById('youtube-iframe-api')) {
      const tag = document.createElement('script');
      tag.id = 'youtube-iframe-api';
      tag.src = 'https://www.youtube.com/iframe_api';
      tag.async = true;
      document.head.appendChild(tag);
    }
  });

  return ytApiPromise;
}

/**
 * Default / web: official YouTube embed via HTML iframe + IFrame API.
 * Native iOS/Android: see `YoutubeEmbed.native.tsx` (react-native-youtube-iframe).
 *
 * Avoids react-native-youtube-iframe → react-native-web-webview on web/SSR.
 */
export function YoutubeEmbed({
  height,
  width,
  showCaption = false,
}: YoutubeEmbedProps) {
  const hostDomId = `melodix-yt-${useId().replace(/:/g, '')}`;
  const mountRef = useRef<HTMLDivElement | null>(null);
  const playerRef = useRef<YtPlayer | null>(null);
  const wantsPlayRef = useRef(false);
  const track = usePlayerStore(selectCurrentTrack);
  const isPlaying = usePlayerStore((s) => s.isPlaying);
  const loadToken = usePlayerStore((s) => s.loadToken);
  const setStatus = usePlayerStore((s) => s.setStatus);
  const setProgress = usePlayerStore((s) => s.setProgress);
  const next = usePlayerStore((s) => s.next);

  const embedHeight = Math.max(MIN_EMBED_SIZE, height);
  const embedWidth =
    typeof width === 'number' ? Math.max(MIN_EMBED_SIZE, width) : width;

  wantsPlayRef.current = isPlaying;

  useEffect(() => {
    if (!track) return;

    let cancelled = false;
    const videoId = track.videoId;

    void (async () => {
      try {
        const YT = await loadYoutubeIframeApi();
        if (cancelled) return;

        const mount = mountRef.current;
        if (!mount) return;

        playerRef.current?.destroy();
        playerRef.current = null;
        mount.innerHTML = '';

        const target = document.createElement('div');
        target.id = hostDomId;
        target.style.width = '100%';
        target.style.height = '100%';
        mount.appendChild(target);

        const playerVars: Record<string, number | string> = {
          autoplay: wantsPlayRef.current ? 1 : 0,
          controls: 1,
          modestbranding: 1,
          rel: 0,
          playsinline: 1,
        };
        if (typeof window !== 'undefined' && window.location?.origin) {
          playerVars.origin = window.location.origin;
        }

        playerRef.current = new YT.Player(target, {
          videoId,
          width: '100%',
          height: '100%',
          playerVars,
          events: {
            onReady: () => {
              if (cancelled) return;
              if (wantsPlayRef.current) {
                playerRef.current?.playVideo();
              } else {
                playerRef.current?.pauseVideo();
              }
            },
            onStateChange: (e) => {
              if (cancelled) return;
              switch (e.data) {
                case YT.PlayerState.PLAYING:
                  setStatus('playing');
                  break;
                case YT.PlayerState.PAUSED:
                  setStatus('paused');
                  break;
                case YT.PlayerState.BUFFERING:
                  setStatus('buffering');
                  break;
                case YT.PlayerState.ENDED:
                  setStatus('ended');
                  next();
                  break;
                default:
                  break;
              }
            },
          },
        });
      } catch {
        // SSR / API load failure — leave empty host.
      }
    })();

    return () => {
      cancelled = true;
      playerRef.current?.destroy();
      playerRef.current = null;
      if (mountRef.current) {
        mountRef.current.innerHTML = '';
      }
    };
  }, [track?.videoId, loadToken, hostDomId, next, setStatus]);

  useEffect(() => {
    const player = playerRef.current;
    if (!player || !track) return;
    try {
      if (isPlaying) {
        player.playVideo();
      } else {
        player.pauseVideo();
      }
    } catch {
      // Player not ready yet.
    }
  }, [isPlaying, track?.videoId, loadToken]);

  useEffect(() => {
    if (!track || typeof window === 'undefined') return;

    let cancelled = false;
    const tick = () => {
      const player = playerRef.current;
      if (!player || cancelled) return;
      try {
        const pos = player.getCurrentTime();
        const dur = player.getDuration();
        if (typeof pos === 'number' && typeof dur === 'number') {
          setProgress(pos, dur);
        }
      } catch {
        // IFrame may not be ready yet.
      }
    };

    tick();
    const id = window.setInterval(tick, 500);
    return () => {
      cancelled = true;
      window.clearInterval(id);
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
        {createElement('div', {
          ref: (el: HTMLDivElement | null) => {
            mountRef.current = el;
          },
          style: {
            width: '100%',
            height: '100%',
          },
        })}
      </View>
      {showCaption ? (
        <Text className="font-sans text-xs text-melodix-faint">
          Fuente YouTube (IFrame oficial · sin audio-only)
        </Text>
      ) : null}
    </View>
  );
}
