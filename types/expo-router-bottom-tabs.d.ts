declare module 'expo-router/build/react-navigation/bottom-tabs/index.js' {
  import type { ComponentType } from 'react';
  import type { EdgeInsets } from 'react-native-safe-area-context';
  import type { StyleProp, ViewStyle } from 'react-native';

  export type BottomTabBarProps = {
    state: {
      index: number;
      routes: { key: string; name: string; params?: object }[];
    };
    descriptors: Record<string, unknown>;
    emitter: unknown;
    navigateToTab: (name: string, params?: object) => void;
    insets: EdgeInsets;
    style?: StyleProp<ViewStyle>;
  };

  export const BottomTabBar: ComponentType<BottomTabBarProps>;
}
