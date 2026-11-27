import { SymbolView } from 'expo-symbols';
import { Pressable, Text, View } from 'react-native';

import { colors, fonts, radii, spacing } from '@/constants/theme';
import { SectionHeader } from '@/components/home/SectionHeader';

type QuickAccessProps = {
  onLiked: () => void;
  onQueue: () => void;
  onUrbanMix: () => void;
  hasQueue: boolean;
  urbanBusy?: boolean;
};

function Shortcut({
  label,
  symbol,
  onPress,
  disabled,
}: {
  label: string;
  symbol: {
    ios: 'heart.fill' | 'list.bullet' | 'flame.fill';
    android: 'favorite' | 'queue_music' | 'local_fire_department';
    web: 'favorite' | 'queue_music' | 'local_fire_department';
  };
  onPress: () => void;
  disabled?: boolean;
}) {
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={label}
      disabled={disabled}
      onPress={onPress}
      style={{
        flex: 1,
        minHeight: 72,
        borderRadius: radii.md,
        backgroundColor: colors.elevated,
        borderCurve: 'continuous',
        padding: spacing.md,
        gap: 8,
        opacity: disabled ? 0.5 : 1,
      }}
    >
      <SymbolView
        name={symbol}
        size={22}
        tintColor={colors.accent}
        weight="semibold"
      />
      <Text
        numberOfLines={1}
        style={{
          color: colors.text,
          fontFamily: fonts.semibold,
          fontSize: 13,
        }}
      >
        {label}
      </Text>
    </Pressable>
  );
}

export function QuickAccess({
  onLiked,
  onQueue,
  onUrbanMix,
  hasQueue,
  urbanBusy,
}: QuickAccessProps) {
  return (
    <View style={{ marginTop: spacing.lg }}>
      <SectionHeader title="Acceso rápido" subtitle="Tus atajos" />
      <View
        style={{
          paddingHorizontal: spacing.screenX,
          flexDirection: 'row',
          gap: spacing.sm,
        }}
      >
        <Shortcut
          label="Me gusta"
          symbol={{
            ios: 'heart.fill',
            android: 'favorite',
            web: 'favorite',
          }}
          onPress={onLiked}
        />
        <Shortcut
          label={hasQueue ? 'En cola' : 'Cola vacía'}
          symbol={{
            ios: 'list.bullet',
            android: 'queue_music',
            web: 'queue_music',
          }}
          onPress={onQueue}
          disabled={!hasQueue}
        />
        <Shortcut
          label="Mix urbano"
          symbol={{
            ios: 'flame.fill',
            android: 'local_fire_department',
            web: 'local_fire_department',
          }}
          onPress={onUrbanMix}
          disabled={urbanBusy}
        />
      </View>
    </View>
  );
}
