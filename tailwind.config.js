/** @type {import('tailwindcss').Config} */
module.exports = {
  // Required for web: css-interop calls colorScheme.set on stylesheet load;
  // with default `media` that throws. Melodix is always-dark via class + set('dark').
  darkMode: 'class',
  content: ['./app/**/*.{js,jsx,ts,tsx}', './components/**/*.{js,jsx,ts,tsx}'],
  presets: [require('nativewind/preset')],
  theme: {
    extend: {
      colors: {
        melodix: {
          bg: '#0A0A0A',
          surface: '#121212',
          elevated: '#181818',
          dock: '#1A1A1A',
          border: 'rgba(255, 255, 255, 0.1)',
          accent: '#e11d2e',
          'accent-soft': '#F43F52',
          'accent-muted': 'rgba(225, 29, 46, 0.22)',
          text: '#FFFFFF',
          muted: '#B3B3B3',
          faint: 'rgba(255, 255, 255, 0.38)',
          glass: 'rgba(18, 18, 20, 0.72)',
          'glass-strong': 'rgba(18, 18, 20, 0.88)',
          'glass-border': 'rgba(255, 255, 255, 0.06)',
        },
      },
      fontFamily: {
        sans: ['Outfit_400Regular'],
        medium: ['Outfit_500Medium'],
        semibold: ['Outfit_600SemiBold'],
        bold: ['Outfit_700Bold'],
      },
      spacing: {
        'mini-player': '54px',
        tabbar: '52px',
        screen: '16px',
      },
      borderRadius: {
        dock: '14px',
      },
    },
  },
  plugins: [],
};
