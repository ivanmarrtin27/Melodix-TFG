import { Image } from 'expo-image';
import { FlatList, Text, View } from 'react-native';

import { SectionHeader } from '@/components/home/SectionHeader';
import { colors, fonts, spacing } from '@/constants/theme';
import type { DeezerArtistHit } from '@/lib/deezer';

type ArtistRowProps = {
  artists: DeezerArtistHit[];
};

export function ArtistRow({ artists }: ArtistRowProps) {
  if (artists.length === 0) return null;

  return (
    <View style={{ marginTop: spacing['2xl'] }}>
      <SectionHeader
        title="Artistas del momento"
        subtitle="Seed ES / LATAM"
      />
      <FlatList
        horizontal
        data={artists}
        keyExtractor={(item) => item.id}
        showsHorizontalScrollIndicator={false}
        contentContainerStyle={{
          paddingHorizontal: spacing.screenX,
          gap: spacing.md,
        }}
        renderItem={({ item }) => (
          <View style={{ width: 88, alignItems: 'center', gap: 8 }}>
            <Image
              source={{ uri: item.imageUrl }}
              style={{
                width: 72,
                height: 72,
                borderRadius: 36,
                backgroundColor: colors.elevated,
              }}
              contentFit="cover"
              recyclingKey={`artist-${item.id}`}
            />
            <Text
              numberOfLines={2}
              style={{
                color: colors.text,
                fontFamily: fonts.medium,
                fontSize: 12,
                textAlign: 'center',
              }}
            >
              {item.name}
            </Text>
          </View>
        )}
      />
    </View>
  );
}
