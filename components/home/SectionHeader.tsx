import { Text, View } from 'react-native';

import { colors, fonts, spacing } from '@/constants/theme';

type SectionHeaderProps = {
  title: string;
  subtitle?: string;
};

export function SectionHeader({ title, subtitle }: SectionHeaderProps) {
  return (
    <View style={{ paddingHorizontal: spacing.screenX, gap: 2, marginBottom: 12 }}>
      <Text
        style={{
          color: colors.text,
          fontFamily: fonts.bold,
          fontSize: 18,
        }}
      >
        {title}
      </Text>
      {subtitle ? (
        <Text
          style={{
            color: colors.muted,
            fontFamily: fonts.regular,
            fontSize: 13,
          }}
        >
          {subtitle}
        </Text>
      ) : null}
    </View>
  );
}
