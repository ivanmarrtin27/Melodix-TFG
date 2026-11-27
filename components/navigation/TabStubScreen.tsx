import { Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { colors, fonts, spacing } from '@/constants/theme';

/** Empty tab body: black canvas + section title. No features. */
export function TabStubScreen({ title }: { title: string }) {
  const insets = useSafeAreaInsets();

  return (
    <View
      style={{
        flex: 1,
        backgroundColor: colors.background,
        paddingTop: insets.top + spacing['2xl'],
        paddingHorizontal: spacing.screenX,
        // Room for floating MelodixTabBar (pill + safe area).
        paddingBottom: insets.bottom + 72,
      }}
    >
      <Text
        style={{
          color: colors.text,
          fontFamily: fonts.bold,
          fontSize: 28,
        }}
      >
        {title}
      </Text>
    </View>
  );
}
