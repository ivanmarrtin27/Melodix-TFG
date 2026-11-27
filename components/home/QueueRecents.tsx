import { Image } from 'expo-image';
import { FlatList, Pressable, Text, View } from 'react-native';

import { SectionHeader } from '@/components/home/SectionHeader';
import { colors, fonts, radii, spacing } from '@/constants/theme';
import { youtubeThumbnailUrl } from '@/lib/player-queue';
import type { Track } from '@/types/track';

type QueueRecentsProps = {
  tracks: Track[];
  currentIndex: number;
  onPressTrack: (index: number) => void;
};

export function QueueRecents({
  tracks,
  currentIndex,
  onPressTrack,
}: QueueRecentsProps) {
  if (tracks.length === 0) return null;

  return (
    <View style={{ marginTop: spacing['2xl'] }}>
      <SectionHeader
        title="Lo último escuchado"
        subtitle="Cola y recientes"
      />
      <FlatList
        horizontal
        data={tracks}
        keyExtractor={(item, index) => `${item.videoId}-${index}`}
        showsHorizontalScrollIndicator={false}
        contentContainerStyle={{
          paddingHorizontal: spacing.screenX,
          gap: spacing.md,
        }}
        renderItem={({ item, index }) => {
          const cover =
            item.thumbnailUrl?.trim() || youtubeThumbnailUrl(item.videoId);
          const active = index === currentIndex;
          return (
            <Pressable
              accessibilityRole="button"
              onPress={() => onPressTrack(index)}
              style={{ width: 120, gap: 8 }}
            >
              <Image
                source={{ uri: cover }}
                style={{
                  width: 120,
                  height: 120,
                  borderRadius: radii.md,
                  backgroundColor: colors.elevated,
                  borderCurve: 'continuous',
                  borderWidth: active ? 2 : 0,
                  borderColor: active ? colors.accent : 'transparent',
                }}
                contentFit="cover"
              />
              <Text
                numberOfLines={2}
                style={{
                  color: colors.text,
                  fontFamily: fonts.semibold,
                  fontSize: 12,
                }}
              >
                {item.title}
              </Text>
              <Text
                numberOfLines={1}
                style={{
                  color: colors.muted,
                  fontFamily: fonts.regular,
                  fontSize: 11,
                }}
              >
                {item.artist}
              </Text>
            </Pressable>
          );
        }}
      />
    </View>
  );
}
