import { Image } from 'expo-image';
import { memo, useState } from 'react';
import { Pressable, Text, View } from 'react-native';

import { SectionHeader } from '@/components/home/SectionHeader';
import { colors, fonts, radii, spacing } from '@/constants/theme';
import type { DeezerChartTrack } from '@/lib/deezer';

const PREVIEW_COUNT = 5;

type Top50SectionProps = {
  tracks: DeezerChartTrack[];
  busyId?: string | null;
  onPressTrack: (track: DeezerChartTrack, index: number) => void;
};

const RankRow = memo(function RankRow({
  rank,
  id,
  title,
  artist,
  coverUrl,
  busy,
  onPress,
}: {
  rank: number;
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
      accessibilityLabel={`${rank}. ${title} · ${artist}`}
      disabled={busy}
      onPress={() => onPress(id)}
      style={{
        flexDirection: 'row',
        alignItems: 'center',
        gap: spacing.md,
        paddingVertical: 8,
        opacity: busy ? 0.6 : 1,
      }}
    >
      <Text
        style={{
          width: 28,
          textAlign: 'center',
          color: rank <= 3 ? colors.accent : colors.muted,
          fontFamily: fonts.bold,
          fontSize: 15,
        }}
      >
        {rank}
      </Text>
      {coverUrl ? (
        <Image
          source={{ uri: coverUrl }}
          style={{
            width: 52,
            height: 52,
            borderRadius: radii.sm,
            backgroundColor: colors.elevated,
            borderCurve: 'continuous',
          }}
          contentFit="cover"
          recyclingKey={`top50-${id}`}
        />
      ) : (
        <View
          style={{
            width: 52,
            height: 52,
            borderRadius: radii.sm,
            backgroundColor: colors.elevated,
            borderCurve: 'continuous',
          }}
        />
      )}
      <View style={{ flex: 1, gap: 2 }}>
        <Text
          numberOfLines={1}
          style={{
            color: colors.text,
            fontFamily: fonts.semibold,
            fontSize: 14,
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
      </View>
    </Pressable>
  );
});

export function Top50Section({
  tracks,
  busyId,
  onPressTrack,
}: Top50SectionProps) {
  const [expanded, setExpanded] = useState(false);

  if (tracks.length === 0) return null;

  const visible = expanded ? tracks.slice(0, 50) : tracks.slice(0, PREVIEW_COUNT);
  const canExpand = tracks.length > PREVIEW_COUNT;

  return (
    <View style={{ marginTop: spacing['2xl'] }}>
      <SectionHeader
        title="Top 50 trap y reggaeton"
        subtitle="Urbano · toca para reproducir"
      />
      <View style={{ paddingHorizontal: spacing.screenX }}>
        {visible.map((track, index) => (
          <RankRow
            key={track.id}
            rank={index + 1}
            id={track.id}
            title={track.title}
            artist={track.artist}
            coverUrl={track.coverUrl}
            busy={busyId === track.id}
            onPress={(id) => {
              const idx = tracks.findIndex((t) => t.id === id);
              if (idx >= 0) onPressTrack(tracks[idx]!, idx);
            }}
          />
        ))}

        {canExpand ? (
          <Pressable
            accessibilityRole="button"
            accessibilityLabel={expanded ? 'Ver menos' : 'Ver más'}
            onPress={() => setExpanded((prev) => !prev)}
            style={{
              marginTop: spacing.sm,
              paddingVertical: spacing.md,
              alignItems: 'center',
              borderRadius: radii.md,
              backgroundColor: colors.elevated,
              borderCurve: 'continuous',
            }}
          >
            <Text
              style={{
                color: colors.accent,
                fontFamily: fonts.semibold,
                fontSize: 14,
              }}
            >
              {expanded ? 'Ver menos' : `Ver más · ${Math.min(tracks.length, 50)}`}
            </Text>
          </Pressable>
        ) : null}
      </View>
    </View>
  );
}
