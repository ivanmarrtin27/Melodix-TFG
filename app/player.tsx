import { Image } from 'expo-image';
import { useRouter } from 'expo-router';
import { SymbolView } from 'expo-symbols';
import { Pressable, Text, View, useWindowDimensions } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { colors, fonts, radii, spacing } from '@/constants/theme';
import {
  coverArtSize,
  coverModeBottomReserve,
} from '@/lib/player-layout';
import { youtubeThumbnailUrl } from '@/lib/player-queue';
import {
  selectCanNext,
  selectCanPrev,
  selectCurrentTrack,
  selectHasQueue,
  usePlayerStore,
} from '@/stores/playerStore';

export default function PlayerScreen() {
  const { back } = useRouter();
  const insets = useSafeAreaInsets();
  const { width, height } = useWindowDimensions();

  const hasQueue = usePlayerStore(selectHasQueue);
  const track = usePlayerStore(selectCurrentTrack);
  const isPlaying = usePlayerStore((s) => s.isPlaying);
  const visualMode = usePlayerStore((s) => s.visualMode);
  const status = usePlayerStore((s) => s.status);
  const canNext = usePlayerStore(selectCanNext);
  const canPrev = usePlayerStore(selectCanPrev);

  const togglePlay = usePlayerStore((s) => s.togglePlay);
  const next = usePlayerStore((s) => s.next);
  const prev = usePlayerStore((s) => s.prev);
  const setVisualMode = usePlayerStore((s) => s.setVisualMode);
  const setUiMode = usePlayerStore((s) => s.setUiMode);

  const coverSize = coverArtSize(width, height);
  const cover =
    track?.thumbnailUrl?.trim() ||
    (track ? youtubeThumbnailUrl(track.videoId) : undefined);

  const close = () => {
    setUiMode('mini');
    back();
  };

  if (!hasQueue || !track) {
    return (
      <View
        style={{
          flex: 1,
          backgroundColor: colors.background,
          alignItems: 'center',
          justifyContent: 'center',
          padding: spacing.xl,
          gap: 12,
        }}
      >
        <Text
          style={{
            color: colors.text,
            fontFamily: fonts.semibold,
            fontSize: 16,
          }}
        >
          Nada en reproducción
        </Text>
        <Pressable onPress={close}>
          <Text style={{ color: colors.accent, fontFamily: fonts.medium }}>
            Cerrar
          </Text>
        </Pressable>
      </View>
    );
  }

  const isCover = visualMode === 'cover';

  return (
    <View
      style={{
        flex: 1,
        backgroundColor: colors.background,
        paddingTop: Math.max(insets.top, 12),
        paddingBottom: Math.max(insets.bottom, 12),
      }}
    >
      <View
        style={{
          flexDirection: 'row',
          alignItems: 'center',
          justifyContent: 'space-between',
          paddingHorizontal: spacing.lg,
          marginBottom: spacing.md,
        }}
      >
        <Pressable
          accessibilityRole="button"
          accessibilityLabel="Cerrar"
          onPress={close}
          hitSlop={10}
          style={{
            width: 40,
            height: 40,
            borderRadius: 20,
            alignItems: 'center',
            justifyContent: 'center',
            backgroundColor: colors.elevated,
          }}
        >
          <SymbolView
            name={{
              ios: 'chevron.down',
              android: 'keyboard_arrow_down',
              web: 'keyboard_arrow_down',
            }}
            size={22}
            tintColor={colors.text}
          />
        </Pressable>

        <View
          style={{
            flexDirection: 'row',
            backgroundColor: colors.elevated,
            borderRadius: radii.pill,
            padding: 3,
            gap: 2,
          }}
        >
          <Pressable
            onPress={() => setVisualMode('cover')}
            style={{
              paddingHorizontal: 14,
              paddingVertical: 7,
              borderRadius: radii.pill,
              backgroundColor: isCover ? colors.accent : 'transparent',
            }}
          >
            <Text
              style={{
                color: colors.text,
                fontFamily: fonts.semibold,
                fontSize: 12,
              }}
            >
              Portada
            </Text>
          </Pressable>
          <Pressable
            onPress={() => setVisualMode('video')}
            style={{
              paddingHorizontal: 14,
              paddingVertical: 7,
              borderRadius: radii.pill,
              backgroundColor: !isCover ? colors.accent : 'transparent',
            }}
          >
            <Text
              style={{
                color: colors.text,
                fontFamily: fonts.semibold,
                fontSize: 12,
              }}
            >
              Vídeo
            </Text>
          </Pressable>
        </View>

        <View style={{ width: 40 }} />
      </View>

      <View
        style={{
          flex: 1,
          alignItems: 'center',
          justifyContent: isCover ? 'flex-start' : 'center',
          paddingHorizontal: spacing.xl,
          paddingBottom: isCover ? coverModeBottomReserve(width) : 24,
          gap: spacing.lg,
        }}
      >
        {isCover && cover ? (
          <Image
            source={{ uri: cover }}
            style={{
              width: coverSize,
              height: coverSize,
              borderRadius: radii.lg,
              backgroundColor: colors.elevated,
              borderCurve: 'continuous',
            }}
            contentFit="cover"
          />
        ) : null}

        {!isCover ? (
          <Text
            style={{
              color: colors.faint,
              fontFamily: fonts.regular,
              fontSize: 12,
              textAlign: 'center',
            }}
          >
            Vídeo YouTube arriba · IFrame oficial ≥200×200
          </Text>
        ) : null}

        <View style={{ alignSelf: 'stretch', gap: 4 }}>
          <Text
            numberOfLines={2}
            style={{
              color: colors.text,
              fontFamily: fonts.bold,
              fontSize: 22,
              textAlign: 'center',
            }}
          >
            {track.title}
          </Text>
          <Text
            numberOfLines={1}
            style={{
              color: colors.muted,
              fontFamily: fonts.medium,
              fontSize: 15,
              textAlign: 'center',
            }}
          >
            {track.artist}
          </Text>
          {status === 'loading' || status === 'buffering' ? (
            <Text
              style={{
                color: colors.faint,
                fontFamily: fonts.regular,
                fontSize: 12,
                textAlign: 'center',
                marginTop: 4,
              }}
            >
              {status === 'loading' ? 'Cargando…' : 'Buffer…'}
            </Text>
          ) : null}
        </View>

        <View
          style={{
            flexDirection: 'row',
            alignItems: 'center',
            gap: 28,
            marginTop: spacing.md,
          }}
        >
          <Pressable
            accessibilityRole="button"
            accessibilityLabel="Anterior"
            disabled={!canPrev}
            onPress={prev}
            style={{ opacity: canPrev ? 1 : 0.35 }}
          >
            <SymbolView
              name={{
                ios: 'backward.fill',
                android: 'skip_previous',
                web: 'skip_previous',
              }}
              size={28}
              tintColor={colors.text}
            />
          </Pressable>

          <Pressable
            accessibilityRole="button"
            accessibilityLabel={isPlaying ? 'Pausar' : 'Reproducir'}
            onPress={togglePlay}
            style={{
              width: 68,
              height: 68,
              borderRadius: 34,
              backgroundColor: colors.accent,
              alignItems: 'center',
              justifyContent: 'center',
            }}
          >
            <SymbolView
              name={{
                ios: isPlaying ? 'pause.fill' : 'play.fill',
                android: isPlaying ? 'pause' : 'play_arrow',
                web: isPlaying ? 'pause' : 'play_arrow',
              }}
              size={30}
              tintColor={colors.text}
              weight="bold"
            />
          </Pressable>

          <Pressable
            accessibilityRole="button"
            accessibilityLabel="Siguiente"
            disabled={!canNext}
            onPress={next}
            style={{ opacity: canNext ? 1 : 0.35 }}
          >
            <SymbolView
              name={{
                ios: 'forward.fill',
                android: 'skip_next',
                web: 'skip_next',
              }}
              size={28}
              tintColor={colors.text}
            />
          </Pressable>
        </View>
      </View>
    </View>
  );
}
