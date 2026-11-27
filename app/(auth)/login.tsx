import { Image } from 'expo-image';
import { Redirect } from 'expo-router';
import { Pressable, Text, View } from 'react-native';

import { colors, fonts, radii, spacing } from '@/constants/theme';
import { useAuth } from '@/contexts/AuthContext';

export default function LoginScreen() {
  const { isLoading, canBrowse, enterGuestMode } = useAuth();

  if (!isLoading && canBrowse) {
    return <Redirect href="/(tabs)" />;
  }

  return (
    <View
      style={{
        flex: 1,
        backgroundColor: colors.background,
        justifyContent: 'center',
        alignItems: 'center',
        paddingHorizontal: spacing['2xl'],
        gap: spacing.xl,
      }}
    >
      <Image
        source={require('@/assets/branding/melodix-logo.png')}
        style={{ width: 88, height: 88 }}
        contentFit="contain"
      />
      <Text
        style={{
          color: colors.text,
          fontFamily: fonts.bold,
          fontSize: 28,
          letterSpacing: 0.5,
        }}
      >
        Melodix
      </Text>
      <Pressable
        onPress={() => void enterGuestMode()}
        style={{
          marginTop: spacing.md,
          backgroundColor: colors.accent,
          paddingVertical: 14,
          paddingHorizontal: 28,
          borderRadius: radii.md,
          minWidth: 200,
          alignItems: 'center',
        }}
      >
        <Text
          style={{
            color: colors.text,
            fontFamily: fonts.semibold,
            fontSize: 16,
          }}
        >
          Continuar
        </Text>
      </Pressable>
    </View>
  );
}
