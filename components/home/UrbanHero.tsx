import { Image } from 'expo-image';
import { ActivityIndicator, Pressable, Text, View } from 'react-native';

import { colors, fonts, radii, spacing } from '@/constants/theme';
import type { DeezerAlbumHit } from '@/lib/deezer';

type UrbanHeroProps = {
  album: DeezerAlbumHit | null;
  loading?: boolean;
  busy?: boolean;
  onPlay: (album: DeezerAlbumHit) => void;
};

export function UrbanHero({ album, loading, busy, onPlay }: UrbanHeroProps) {
  if (loading && !album) {
    return (
      <View
        style={{
          marginHorizontal: spacing.screenX,
          height: 168,
          borderRadius: radii.lg,
          backgroundColor: colors.elevated,
          alignItems: 'center',
          justifyContent: 'center',
          borderCurve: 'continuous',
        }}
      >
        <ActivityIndicator color={colors.accent} />
      </View>
    );
  }

  if (!album) return null;

  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={`Reproducir ${album.title} de ${album.artist}`}
      disabled={busy}
      onPress={() => onPlay(album)}
      style={{
        marginHorizontal: spacing.screenX,
        borderRadius: radii.lg,
        overflow: 'hidden',
        backgroundColor: colors.elevated,
        borderCurve: 'continuous',
        minHeight: 168,
      }}
    >
      <Image
        source={{ uri: album.coverUrl }}
        style={{ position: 'absolute', left: 0, right: 0, top: 0, bottom: 0 }}
        contentFit="cover"
        recyclingKey={`hero-${album.id}`}
      />
      <View
        style={{
          flex: 1,
          padding: spacing.lg,
          justifyContent: 'flex-end',
          gap: 6,
          backgroundColor: 'rgba(0,0,0,0.55)',
          minHeight: 168,
        }}
      >
        <Text
          style={{
            color: colors.accentSoft,
            fontFamily: fonts.semibold,
            fontSize: 12,
            letterSpacing: 0.4,
            textTransform: 'uppercase',
          }}
        >
          Novedades urbanas
        </Text>
        <Text
          numberOfLines={2}
          style={{
            color: colors.text,
            fontFamily: fonts.bold,
            fontSize: 22,
          }}
        >
          {album.title}
        </Text>
        <Text
          numberOfLines={1}
          style={{
            color: colors.muted,
            fontFamily: fonts.medium,
            fontSize: 14,
          }}
        >
          {album.artist}
        </Text>
        <View
          style={{
            alignSelf: 'flex-start',
            marginTop: 8,
            backgroundColor: colors.accent,
            paddingHorizontal: 16,
            paddingVertical: 8,
            borderRadius: radii.pill,
            opacity: busy ? 0.7 : 1,
          }}
        >
          {busy ? (
            <ActivityIndicator color={colors.text} size="small" />
          ) : (
            <Text
              style={{
                color: colors.text,
                fontFamily: fonts.semibold,
                fontSize: 13,
              }}
            >
              Reproducir
            </Text>
          )}
        </View>
      </View>
    </Pressable>
  );
}
