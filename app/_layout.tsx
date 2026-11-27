import '@/lib/always-dark';

import {
  Outfit_400Regular,
  Outfit_500Medium,
  Outfit_600SemiBold,
  Outfit_700Bold,
} from '@expo-google-fonts/outfit';
import { useFonts } from 'expo-font';
import {
  Stack,
  ThemeProvider,
  useRootNavigationState,
  useRouter,
  useSegments,
} from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { StatusBar } from 'expo-status-bar';
import { useEffect } from 'react';
import { Text, View } from 'react-native';
import 'react-native-reanimated';

import { YoutubePlayerHost } from '@/components/player/YoutubePlayerHost';
import { AuthProvider, useAuth } from '@/contexts/AuthContext';
import { colors, melodixTheme } from '@/constants/theme';

import '../global.css';

export { ErrorBoundary } from 'expo-router';

export const unstable_settings = {
  anchor: '(tabs)',
};

SplashScreen.preventAutoHideAsync();

function RootNavigator() {
  const { session, isLoading, isProfileLoading, hasAdAccess, canBrowse } =
    useAuth();
  const segments = useSegments();
  const router = useRouter();
  const navigationState = useRootNavigationState();

  const bootstrapping = isLoading || (!!session && isProfileLoading);

  useEffect(() => {
    if (bootstrapping || !navigationState?.key) return;

    const group = segments[0];
    const inAuthGroup = group === '(auth)';
    const inAdGate = group === '(ad-gate)';

    if (!canBrowse) {
      if (!inAuthGroup) {
        router.replace('/(auth)/login');
      }
      return;
    }

    if (!hasAdAccess) {
      if (!inAdGate) {
        router.replace('/(ad-gate)');
      }
      return;
    }

    if (inAuthGroup || inAdGate) {
      router.replace('/(tabs)');
    }
  }, [
    canBrowse,
    bootstrapping,
    hasAdAccess,
    segments,
    router,
    navigationState?.key,
  ]);

  return (
    <>
      <Stack
        screenOptions={{
          headerShown: false,
          contentStyle: { backgroundColor: colors.background },
        }}
      >
        <Stack.Screen name="(auth)" />
        <Stack.Screen name="(ad-gate)" />
        <Stack.Screen name="(tabs)" />
        <Stack.Screen
          name="player"
          options={{
            presentation: 'modal',
            animation: 'slide_from_bottom',
            headerShown: false,
          }}
        />
      </Stack>
      {bootstrapping ? (
        <View
          style={{
            position: 'absolute',
            top: 0,
            right: 0,
            bottom: 0,
            left: 0,
            backgroundColor: colors.background,
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          <Text style={{ color: colors.text }}>…</Text>
        </View>
      ) : null}
    </>
  );
}

export default function RootLayout() {
  const [loaded, error] = useFonts({
    Outfit_400Regular,
    Outfit_500Medium,
    Outfit_600SemiBold,
    Outfit_700Bold,
  });

  useEffect(() => {
    if (error) throw error;
  }, [error]);

  useEffect(() => {
    if (loaded) {
      SplashScreen.hideAsync();
    }
  }, [loaded]);

  if (!loaded) {
    return null;
  }

  return (
    <ThemeProvider value={melodixTheme}>
      <AuthProvider>
        <View style={{ flex: 1, backgroundColor: colors.background }}>
          <StatusBar style="light" />
          <RootNavigator />
          <YoutubePlayerHost />
        </View>
      </AuthProvider>
    </ThemeProvider>
  );
}
