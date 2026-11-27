import { DarkTheme } from 'expo-router';

/**
 * Melodix design tokens — single source for StyleSheet / navigation colors.
 * Keep in sync with `tailwind.config.js` (NativeWind classes).
 *
 * Accent unified with Melodix-Web (`--accent-color: #e11d2e`).
 */
export const colors = {
  /** Melodix-Web `--bg-primary`. */
  background: '#0A0A0A',
  /** Melodix-Web `--bg-secondary`. */
  surface: '#121212',
  /** Melodix-Web `--bg-card`. */
  elevated: '#181818',
  /** Floating dock chrome (tabs pill / mini card) — web `#1a1a1a`. */
  dock: '#1A1A1A',
  border: 'rgba(255, 255, 255, 0.1)',
  /** Melodix-Web `--accent-color`. */
  accent: '#e11d2e',
  accentSoft: '#F43F52',
  /** Active tab bubble (accent wash over dock). */
  accentMuted: 'rgba(225, 29, 46, 0.22)',
  accentMutedBorder: 'rgba(225, 29, 46, 0.28)',
  text: '#FFFFFF',
  muted: '#B3B3B3',
  faint: 'rgba(255, 255, 255, 0.38)',
  /** Floating glass chrome (legacy / overlays). */
  glass: 'rgba(18, 18, 20, 0.72)',
  glassStrong: 'rgba(18, 18, 20, 0.88)',
  glassBorder: 'rgba(255, 255, 255, 0.06)',
  glassBorderSubtle: 'rgba(255, 255, 255, 0.06)',
  overlay: 'rgba(0, 0, 0, 0.55)',
} as const;

export const spacing = {
  xs: 4,
  sm: 8,
  md: 12,
  lg: 16,
  xl: 20,
  '2xl': 24,
  '3xl': 32,
  /** Horizontal padding for screens (Home / tabs / auth). */
  screenX: 16,
  /** Legacy stub height; real mini dock ≈ chrome + pill. */
  miniPlayer: 256,
} as const;

export const radii = {
  sm: 8,
  md: 12,
  lg: 16,
  xl: 20,
  /** Mini-player card (web `.mini-player-card`). */
  dock: 14,
  pill: 999,
} as const;

export const fonts = {
  regular: 'Outfit_400Regular',
  medium: 'Outfit_500Medium',
  semibold: 'Outfit_600SemiBold',
  bold: 'Outfit_700Bold',
} as const;

export const shadows = {
  dock: '0 6px 18px rgba(0,0,0,0.35)',
  mini: '0 6px 18px rgba(0,0,0,0.35)',
} as const;

export const melodixTheme = {
  ...DarkTheme,
  dark: true,
  colors: {
    ...DarkTheme.colors,
    primary: colors.accent,
    background: colors.background,
    card: colors.surface,
    text: colors.text,
    border: colors.border,
    notification: colors.accentSoft,
  },
} as const;
