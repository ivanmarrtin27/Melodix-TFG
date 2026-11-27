import { SymbolView } from 'expo-symbols';
import { Pressable, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { colors, fonts, radii, spacing } from '@/constants/theme';

type TabKey = 'index' | 'search' | 'library' | 'profile';

type TabRoute = {
  key: string;
  name: string;
};

type TabEmitter = {
  emit: (event: {
    type: string;
    target: string;
    canPreventDefault?: boolean;
  }) => { defaultPrevented?: boolean };
};

export type MelodixTabBarProps = {
  state: {
    index: number;
    routes: TabRoute[];
  };
  emitter: TabEmitter;
  navigateToTab: (routeKey: string) => void;
};

const TABS: {
  key: TabKey;
  label: string;
  symbol: {
    ios: 'house' | 'magnifyingglass' | 'books.vertical' | 'person';
    android: 'home' | 'search' | 'local_library' | 'person';
    web: 'home' | 'search' | 'local_library' | 'person';
  };
}[] = [
  {
    key: 'index',
    label: 'Inicio',
    symbol: { ios: 'house', android: 'home', web: 'home' },
  },
  {
    key: 'search',
    label: 'Buscar',
    symbol: { ios: 'magnifyingglass', android: 'search', web: 'search' },
  },
  {
    key: 'library',
    label: 'Biblioteca',
    symbol: { ios: 'books.vertical', android: 'local_library', web: 'local_library' },
  },
  {
    key: 'profile',
    label: 'Perfil',
    symbol: { ios: 'person', android: 'person', web: 'person' },
  },
];

function routeNameToTabKey(name: string): TabKey | null {
  if (name === 'index' || name === 'search' || name === 'library' || name === 'profile') {
    return name;
  }
  return null;
}

/**
 * Floating pill tab bar — same 4 destinations as Melodix-Web BottomNav.
 * Minimal chrome: no mini-player, no morph.
 */
export function MelodixTabBar({ state, emitter, navigateToTab }: MelodixTabBarProps) {
  const insets = useSafeAreaInsets();
  const activeKey = routeNameToTabKey(state.routes[state.index]?.name ?? '');

  return (
    <View
      pointerEvents="box-none"
      style={{
        position: 'absolute',
        left: 0,
        right: 0,
        bottom: 0,
        paddingHorizontal: spacing.lg,
        paddingBottom: Math.max(insets.bottom, spacing.sm) + spacing.sm,
        backgroundColor: 'transparent',
      }}
    >
      <View
        style={{
          alignSelf: 'center',
          width: '100%',
          maxWidth: 448,
          flexDirection: 'row',
          alignItems: 'center',
          borderRadius: radii.pill,
          padding: 3,
          backgroundColor: colors.dock,
          borderWidth: 1,
          borderColor: colors.glassBorder,
        }}
      >
        {TABS.map((tab) => {
          const active = activeKey === tab.key;
          const route = state.routes.find((r) => r.name === tab.key);
          if (!route) return null;

          return (
            <Pressable
              key={tab.key}
              accessibilityRole="button"
              accessibilityState={{ selected: active }}
              accessibilityLabel={tab.label}
              onPress={() => {
                const event = emitter.emit({
                  type: 'tabPress',
                  target: route.key,
                  canPreventDefault: true,
                });
                if (!active && !event.defaultPrevented) {
                  navigateToTab(route.key);
                }
              }}
              style={{
                flex: 1,
                flexDirection: 'row',
                alignItems: 'center',
                justifyContent: 'center',
                gap: 5,
                paddingVertical: 10,
                borderRadius: radii.pill,
                backgroundColor: active ? colors.accentMuted : 'transparent',
                borderWidth: active ? 1 : 0,
                borderColor: active ? colors.accentMutedBorder : 'transparent',
              }}
            >
              <SymbolView
                name={tab.symbol}
                size={20}
                tintColor={active ? colors.accent : colors.faint}
                weight={active ? 'semibold' : 'regular'}
              />
              <Text
                numberOfLines={1}
                style={{
                  color: active ? colors.text : colors.faint,
                  fontFamily: fonts.semibold,
                  fontSize: 10,
                  letterSpacing: 0.1,
                }}
              >
                {tab.label}
              </Text>
            </Pressable>
          );
        })}
      </View>
    </View>
  );
}
