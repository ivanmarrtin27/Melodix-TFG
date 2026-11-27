import { Redirect, useRouter } from 'expo-router';
import { Pressable, Text, View } from 'react-native';

import { colors, fonts, radii, spacing } from '@/constants/theme';
import { useAuth } from '@/contexts/AuthContext';

export default function RegisterScreen() {
  const { isLoading, canBrowse, enterGuestMode } = useAuth();
  const { replace } = useRouter();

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
        gap: spacing.lg,
      }}
    >
      <Text
        style={{
          color: colors.text,
          fontFamily: fonts.bold,
          fontSize: 24,
        }}
      >
        Registro
      </Text>
      <Pressable
        onPress={() => void enterGuestMode()}
        style={{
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
      <Pressable onPress={() => replace('/(auth)/login')}>
        <Text style={{ color: colors.muted, fontFamily: fonts.medium }}>
          Login
        </Text>
      </Pressable>
    </View>
  );
}
