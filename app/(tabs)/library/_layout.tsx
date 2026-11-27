import { Stack } from 'expo-router';

import { colors } from '@/constants/theme';

export default function LibraryStackLayout() {
  return (
    <Stack
      screenOptions={{
        headerShown: false,
        contentStyle: { backgroundColor: colors.background },
      }}
    >
      <Stack.Screen name="index" />
      <Stack.Screen name="favorites" />
      <Stack.Screen name="[playlistId]" />
    </Stack>
  );
}
