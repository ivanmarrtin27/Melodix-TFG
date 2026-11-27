import { colorScheme } from 'nativewind';

/**
 * Melodix is always-dark.
 * Web + NativeWind v4: `darkMode: 'class'` + `.dark` on <html> so css-interop
 * can call colorScheme.set without the `media` crash.
 */
if (typeof document !== 'undefined') {
  document.documentElement.classList.add('dark');
}

colorScheme.set('dark');
