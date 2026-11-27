import { Tabs } from 'expo-router';
import { useEffect } from 'react';
import { View } from 'react-native';

import {
  MelodixTabBar,
  type MelodixTabBarProps,
} from '@/components/navigation/MelodixTabBar';
import { MiniPlayer } from '@/components/player/MiniPlayer';
import { colors } from '@/constants/theme';
import { useAuth } from '@/contexts/AuthContext';
import { useLibraryStore } from '@/stores/libraryStore';

export default function TabsLayout() {
  const { user } = useAuth();
  const refreshFavorites = useLibraryStore((s) => s.refreshFavorites);
  const resetLibrary = useLibraryStore((s) => s.reset);

  useEffect(() => {
    if (user?.id) {
      void refreshFavorites();
    } else {
      resetLibrary();
    }
  }, [user?.id, refreshFavorites, resetLibrary]);

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <Tabs
        tabBar={({ state, emitter, navigateToTab }) => (
          <MelodixTabBar
            state={state}
            emitter={emitter as MelodixTabBarProps['emitter']}
            navigateToTab={navigateToTab}
          />
        )}
        screenOptions={{
          headerShown: false,
          sceneStyle: {
            backgroundColor: colors.background,
          },
        }}
      >
        <Tabs.Screen name="index" options={{ title: 'Inicio' }} />
        <Tabs.Screen name="search" options={{ title: 'Buscar' }} />
        <Tabs.Screen name="library" options={{ title: 'Biblioteca' }} />
        <Tabs.Screen name="profile" options={{ title: 'Perfil' }} />
      </Tabs>
      <MiniPlayer />
    </View>
  );
}
