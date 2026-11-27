import { Text, View } from 'react-native';

import { colors, fonts, spacing } from '@/constants/theme';
import { getGreetingSubtitle, getTimeGreeting } from '@/lib/greeting';

type HomeHeaderProps = {
  displayName?: string | null;
};

export function HomeHeader({ displayName }: HomeHeaderProps) {
  const greeting = getTimeGreeting();
  const subtitle = getGreetingSubtitle();
  const name = displayName?.trim();

  return (
    <View
      style={{
        paddingHorizontal: spacing.screenX,
        paddingTop: spacing.md,
        paddingBottom: spacing.lg,
        gap: 4,
      }}
    >
      <Text
        style={{
          color: colors.faint,
          fontFamily: fonts.medium,
          fontSize: 13,
          letterSpacing: 0.2,
        }}
      >
        Melodix
      </Text>
      <Text
        style={{
          color: colors.text,
          fontFamily: fonts.bold,
          fontSize: 26,
        }}
      >
        {name ? `${greeting}, ${name}` : greeting}
      </Text>
      <Text
        style={{
          color: colors.muted,
          fontFamily: fonts.regular,
          fontSize: 14,
        }}
      >
        {subtitle}
      </Text>
    </View>
  );
}
