import { Image } from 'expo-image';
import { memo } from 'react';
import { FlatList, Pressable, Text, View } from 'react-native';

import { SectionHeader } from '@/components/home/SectionHeader';
import { colors, fonts, radii, spacing } from '@/constants/theme';
import type { DeezerChartTrack } from '@/lib/deezer';

const CARD_W = 132;

type TrackRowProps = {
  title: string;
  subtitle?: string;
  tracks: DeezerChartTrack[];
  busyId?: string | null;
  onPressTrack: (track: DeezerChartTrack, index: number) => void;
};

const TrackCard = memo(function TrackCard({
  id,
  title,
  artist,
  coverUrl,
  busy,
  onPress,
}: {
  id: string;
  title: string;
  artist: string;
  coverUrl: string;
  busy: boolean;
  onPress: (id: string) => void;
}) {
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={`${title} · ${artist}`}
      disabled={busy}
      onPress={() => onPress(id)}
      style={{ width: CARD_W, gap: 8, opacity: busy ? 0.6 : 1 }}
    >
      {coverUrl ? (
        <Image
          source={{ uri: coverUrl }}
          style={{
            width: CARD_W,
            height: CARD_W,
            borderRadius: radii.md,
            backgroundColor: colors.elevated,
            borderCurve: 'continuous',
          }}
          contentFit="cover"
          recyclingKey={`track-card-${id}`}
        />
      ) : (
        <View
          style={{
            width: CARD_W,
            height: CARD_W,
            borderRadius: radii.md,
            backgroundColor: colors.elevated,
            borderCurve: 'continuous',
          }}
        />
      )}
      <Text
        numberOfLines={2}
        style={{
          color: colors.text,
          fontFamily: fonts.semibold,
          fontSize: 13,
        }}
      >
        {title}
      </Text>
      <Text
        numberOfLines={1}
        style={{
          color: colors.muted,
          fontFamily: fonts.regular,
          fontSize: 12,
        }}
      >
        {artist}
      </Text>
    </Pressable>
  );
});

export function TrackRow({
  title,
  subtitle,
  tracks,
  busyId,
  onPressTrack,
}: TrackRowProps) {
  if (tracks.length === 0) return null;

  return (
    <View style={{ marginTop: spacing['2xl'] }}>
      <SectionHeader title={title} subtitle={subtitle} />
      <FlatList
        horizontal
        data={tracks}
        keyExtractor={(item) => item.id}
        showsHorizontalScrollIndicator={false}
        contentContainerStyle={{
          paddingHorizontal: spacing.screenX,
          gap: spacing.md,
        }}
        renderItem={({ item }) => (
          <TrackCard
            id={item.id}
            title={item.title}
            artist={item.artist}
            coverUrl={item.coverUrl}
            busy={busyId === item.id}
            onPress={(id) => {
              const idx = tracks.findIndex((t) => t.id === id);
              if (idx >= 0) onPressTrack(tracks[idx]!, idx);
            }}
          />
        )}
      />
    </View>
  );
}
