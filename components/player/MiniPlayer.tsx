import { Image } from 'expo-image';
import { useRouter } from 'expo-router';
import { SymbolView } from 'expo-symbols';
import { Pressable, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import {
  FLOATING_DOCK_BOTTOM_INSET,
  FLOATING_DOCK_GAP,
  FLOATING_DOCK_GUTTER,
  FLOATING_DOCK_MAX_WIDTH,
  FLOATING_TAB_PILL_HEIGHT,
  MINI_CHROME_HEIGHT,
} from '@/constants/layout';
import { colors, fonts, radii } from '@/constants/theme';
import { youtubeThumbnailUrl } from '@/lib/player-queue';
import {
  selectCurrentTrack,
  selectHasQueue,
  selectProgressRatio,
  usePlayerStore,
} from '@/stores/playerStore';

/**
 * Slim mini chrome above the floating tab pill.
 * YouTube IFrame stays in YoutubePlayerHost (corner) while playing.
 */
export function MiniPlayer() {
  const { push } = useRouter();
  const insets = useSafeAreaInsets();
  const hasQueue = usePlayerStore(selectHasQueue);
  const track = usePlayerStore(selectCurrentTrack);
  const isPlaying = usePlayerStore((s) => s.isPlaying);
  const status = usePlayerStore((s) => s.status);
  const progress = usePlayerStore(selectProgressRatio);
  const togglePlay = usePlayerStore((s) => s.togglePlay);
  const setUiMode = usePlayerStore((s) => s.setUiMode);

  if (!hasQueue || !track) return null;

  const cover =
    track.thumbnailUrl?.trim() || youtubeThumbnailUrl(track.videoId);
  const bottom =
    Math.max(insets.bottom, 0) +
    FLOATING_DOCK_BOTTOM_INSET +
    FLOATING_TAB_PILL_HEIGHT +
    FLOATING_DOCK_GAP;

  const openFull = () => {
    setUiMode('full');
    push('/player');
  };

  return (
    <View
      pointerEvents="box-none"
      style={{
        position: 'absolute',
        left: 0,
        right: 0,
        bottom,
        paddingHorizontal: FLOATING_DOCK_GUTTER,
        zIndex: 80,
      }}
    >
      <View
        style={{
          alignSelf: 'center',
          width: '100%',
          maxWidth: FLOATING_DOCK_MAX_WIDTH,
          height: MINI_CHROME_HEIGHT,
          borderRadius: radii.dock,
          backgroundColor: colors.dock,
          borderWidth: 1,
          borderColor: colors.glassBorder,
          overflow: 'hidden',
          borderCurve: 'continuous',
        }}
      >
        <View
          style={{
            height: 2,
            width: `${Math.round(progress * 100)}%`,
            backgroundColor: colors.accent,
          }}
        />
        <View
          style={{
            flex: 1,
            flexDirection: 'row',
            alignItems: 'center',
            paddingHorizontal: 10,
            gap: 10,
          }}
        >
          <Pressable
            accessibilityRole="button"
            accessibilityLabel="Abrir reproductor"
            onPress={openFull}
            style={{
              flex: 1,
              flexDirection: 'row',
              alignItems: 'center',
              gap: 10,
            }}
          >
            <Image
              source={{ uri: cover }}
              style={{
                width: 36,
                height: 36,
                borderRadius: 8,
                backgroundColor: colors.elevated,
                borderCurve: 'continuous',
              }}
              contentFit="cover"
            />
            <View style={{ flex: 1, gap: 1 }}>
              <Text
                numberOfLines={1}
                style={{
                  color: colors.text,
                  fontFamily: fonts.semibold,
                  fontSize: 13,
                }}
              >
                {track.title}
              </Text>
              <Text
                numberOfLines={1}
                style={{
                  color: colors.muted,
                  fontFamily: fonts.regular,
                  fontSize: 11,
                }}
              >
                {status === 'loading' ? 'Cargando…' : track.artist}
              </Text>
            </View>
          </Pressable>
          <Pressable
            accessibilityRole="button"
            accessibilityLabel={isPlaying ? 'Pausar' : 'Reproducir'}
            hitSlop={8}
            onPress={togglePlay}
            style={{
              width: 36,
              height: 36,
              borderRadius: 18,
              alignItems: 'center',
              justifyContent: 'center',
              backgroundColor: colors.accent,
            }}
          >
            <SymbolView
              name={{
                ios: isPlaying ? 'pause.fill' : 'play.fill',
                android: isPlaying ? 'pause' : 'play_arrow',
                web: isPlaying ? 'pause' : 'play_arrow',
              }}
              size={18}
              tintColor={colors.text}
              weight="bold"
            />
          </Pressable>
        </View>
      </View>
    </View>
  );
}
