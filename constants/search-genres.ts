/**
 * Géneros idle de Buscar — port de Melodix-Web `packages/shared/src/genres.js`.
 * Tap → búsqueda YouTube (EF); sin Deezer genre pages ni stream.
 */
export type SearchGenre = {
  id: string;
  name: string;
  color: string;
  tagline: string;
  /** SF Symbol name for expo-symbols. */
  symbol: string;
};

export const SEARCH_GENRES: SearchGenre[] = [
  {
    id: 'pop',
    name: 'Pop',
    color: '#e11d8c',
    tagline: 'Hits globales',
    symbol: 'mic.fill',
  },
  {
    id: 'rock',
    name: 'Rock',
    color: '#dc2626',
    tagline: 'Guitarra y escenario',
    symbol: 'opticaldisc',
  },
  {
    id: 'reggaeton',
    name: 'Reggaeton',
    color: '#ea580c',
    tagline: 'Perreo & urbano',
    symbol: 'flame.fill',
  },
  {
    id: 'hiphop',
    name: 'Hip-Hop',
    color: '#ca8a04',
    tagline: 'Rap esencial',
    symbol: 'headphones',
  },
  {
    id: 'electronic',
    name: 'Electrónica',
    color: '#0891b2',
    tagline: 'Dance & club',
    symbol: 'radio',
  },
  {
    id: 'rnb',
    name: 'R&B',
    color: '#9333ea',
    tagline: 'Soul contemporáneo',
    symbol: 'heart.fill',
  },
  {
    id: 'flamenco',
    name: 'Flamenco',
    color: '#b91c1c',
    tagline: 'Raíz y fusión',
    symbol: 'music.note',
  },
  {
    id: 'indie',
    name: 'Indie',
    color: '#65a30d',
    tagline: 'Alternativo',
    symbol: 'leaf.fill',
  },
  {
    id: 'jazz',
    name: 'Jazz',
    color: '#4f46e5',
    tagline: 'Improvisación',
    symbol: 'music.quarternote.3',
  },
  {
    id: 'classical',
    name: 'Clásica',
    color: '#78716c',
    tagline: 'Orquesta & cámara',
    symbol: 'trophy.fill',
  },
  {
    id: 'metal',
    name: 'Metal',
    color: '#52525b',
    tagline: 'Peso y potencia',
    symbol: 'bolt.fill',
  },
  {
    id: 'latin',
    name: 'Latina',
    color: '#d97706',
    tagline: 'Ritmo latino',
    symbol: 'sun.max.fill',
  },
];
