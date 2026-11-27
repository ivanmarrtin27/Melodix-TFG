import { useRouter } from 'expo-router';
import { Pressable, Text, View, useWindowDimensions } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { YoutubeEmbed } from '@/components/player/YoutubeEmbed';
import {
  FLOATING_TAB_PILL_HEIGHT,
  MINI_CHROME_HEIGHT,
} from '@/constants/layout';
import {
  coverSecondaryEmbedSize,
  videoPrimaryEmbedHeight,
  videoPrimaryEmbedWidth,
} from '@/lib/player-layout';
import { MIN_EMBED_SIZE } from '@/lib/player-queue';
import {
  selectHasQueue,
  usePlayerStore,
} from '@/stores/playerStore';

/**
 * Single official YouTube IFrame host for the whole app.
 *
 * - Full `/player` + cover mode: compact ≥200×200 secondary block at bottom.
 * - Full `/player` + video mode: large centered IFrame (still ≥200).
 * - Tabs / mini: corner overlay while playing — never inside the tab-bar column.
 *
 * Hard limit: no opacity:0 / 1px / off-screen hide. Visible ≥200×200 while playing.
 */
export function YoutubePlayerHost() {
  const { push } = useRouter();
  const insets = useSafeAreaInsets();
  const { width, height } = useWindowDimensions();
  const hasQueue = usePlayerStore(selectHasQueue);
  const uiMode = usePlayerStore((s) => s.uiMode);
  const visualMode = usePlayerStore((s) => s.visualMode);
  const isPlaying = usePlayerStore((s) => s.isPlaying);
  const setUiMode = usePlayerStore((s) => s.setUiMode);

  const showFull = hasQueue && uiMode === 'full';
  const showMiniCorner = hasQueue && uiMode !== 'full' && isPlaying;

  if (!showFull && !showMiniCorner) return null;

  const coverSecondary = coverSecondaryEmbedSize(width);
  const videoPrimary = videoPrimaryEmbedWidth(width);
  const videoHeight = videoPrimaryEmbedHeight(width, height);

  const isVideoFocus = showFull && visualMode === 'video';
  const size = showFull
    ? isVideoFocus
      ? videoPrimary
      : coverSecondary
    : MIN_EMBED_SIZE;
  const embedHeight = showFull && isVideoFocus ? videoHeight : size;

  const dockBottom =
    Math.max(insets.bottom, 10) +
    FLOATING_TAB_PILL_HEIGHT +
    MINI_CHROME_HEIGHT +
    20;

  const openFull = () => {
    setUiMode('full');
    push('/player');
  };

  /** Align with `/player` header (safe top + grabber + pill row). */
  const fullTop = Math.max(insets.top, 12) + 56;

  return (
    <View
      pointerEvents="box-none"
      style={
        showFull
          ? isVideoFocus
            ? {
                position: 'absolute',
                left: 0,
                right: 0,
                top: fullTop,
                alignItems: 'center',
                zIndex: 100,
              }
            : {
                position: 'absolute',
                left: 0,
                right: 0,
                bottom: Math.max(insets.bottom, 10) + 4,
                alignItems: 'center',
                zIndex: 100,
              }
          : {
              position: 'absolute',
              right: 12,
              bottom: dockBottom,
              zIndex: 90,
              width: size,
            }
      }
    >
      <View
        className={`overflow-hidden rounded-2xl bg-melodix-elevated ${
          showFull && !isVideoFocus
            ? 'border border-white/10'
            : 'border border-white/15'
        }`}
        style={{
          borderCurve: 'continuous',
          width: size,
          boxShadow:
            showFull && !isVideoFocus
              ? '0 4px 14px rgba(0,0,0,0.4)'
              : '0 8px 20px rgba(0,0,0,0.5)',
        }}
      >
        {!showFull ? (
          <Pressable
            accessibilityRole="button"
            accessibilityLabel="Abrir reproductor"
            onPress={openFull}
            className="flex-row items-center justify-between px-2 py-1"
          >
            <Text className="font-medium text-[10px] text-melodix-faint">
              YouTube
            </Text>
            <Text className="font-sans text-[10px] text-melodix-faint">
              ≥{MIN_EMBED_SIZE} · tocar
            </Text>
          </Pressable>
        ) : null}
        <YoutubeEmbed
          height={embedHeight}
          width={size}
          showCaption={showFull && !isVideoFocus}
        />
      </View>
    </View>
  );
}
