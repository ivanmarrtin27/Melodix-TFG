/**
 * Melodix Home brand filter — urbano español / latino actual.
 * Seed artists drive catalog ranking; off-brand noise is dropped.
 */

/** Urbano ES / LATAM actual — ancla de Inicio (hero, novedades, mix, artistas). */
export const URBAN_SEED_ARTISTS = [
  'Quevedo',
  'Bad Bunny',
  'Eladio Carrion',
  'Saiko',
  'Feid',
  'Rauw Alejandro',
  'Myke Towers',
  'Mora',
  'Jhayco',
  'Clarent',
  'Don Kbrn',
  'Ozuna',
  'Anuel AA',
  'Karol G',
  'J Balvin',
  'Bryant Myers',
] as const;

const OFF_BRAND =
  /soundtrack|original motion picture|original score|\bscore\b|broadway|cast recording|orchestra|philharmonic|symphon|opera\b|ballet|video game|disney|pixar|lofi beats|study beats|meditation|yoga|white noise|audiobook|podcast|christmas hits|kids songs|nursery rhymes|classical hits|mozart|beethoven|bach\b|deathcore|metalcore|\bpunk\b|\bmetal\b/i;

const ON_BRAND_HINT =
  /reggaeton|reggaet[oó]n|urbano|latin(?:o|a)?|dembow|perreo|espa[nñ]ol|castellano|corrido|salsa|bachata|cumbia|trap (?:latino|espa[nñ]ol)|latin trap|pop latino|musica urbana|música urbana/i;

const BLOCKED_ARTISTS =
  /^(planet b|the locust|dead cross|kool keith|dr\.?\s*octagon)$/i;

function normalizeArtist(name: string): string {
  return name
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .trim();
}

const SEED_NORMALIZED = URBAN_SEED_ARTISTS.map((name) =>
  normalizeArtist(name),
);

/** Primary artist token (before feat / & / x). */
function primaryArtist(artistName: string): string {
  return (
    artistName.split(/[,&]| feat\.? | ft\.? |\s+x\s+/i)[0]?.trim() ??
    artistName
  );
}

export function isBlockedHomeArtist(artistName = ''): boolean {
  const raw = String(artistName || '').trim();
  if (!raw) return false;
  if (BLOCKED_ARTISTS.test(raw)) return true;
  const primary = primaryArtist(raw);
  return primary !== raw && BLOCKED_ARTISTS.test(primary);
}

/** True if artist (or primary) matches a seed (accent-insensitive). */
export function matchesUrbanSeed(artistName: string): boolean {
  const primary = normalizeArtist(primaryArtist(artistName));
  if (!primary) return false;
  return SEED_NORMALIZED.some(
    (seed) => primary === seed || primary.includes(seed) || seed.includes(primary),
  );
}

export function isOnBrandHomeItem(title: string, artist: string): boolean {
  if (isBlockedHomeArtist(artist)) return false;
  const blob = `${title} ${artist}`;
  if (OFF_BRAND.test(blob)) return false;
  if (/various artists|varios artistas|multi-?artists|compilation/i.test(artist)) {
    return ON_BRAND_HINT.test(blob);
  }
  // Seed artist hits always pass; genre searches still pass unless off-brand.
  return true;
}

export function prefersUrbanHint(title: string, artist: string): boolean {
  if (matchesUrbanSeed(artist)) return true;
  return ON_BRAND_HINT.test(`${title} ${artist}`);
}

/** Rank: seed artist first, then urban keyword hints. */
export function urbanRankScore(title: string, artist: string): number {
  if (matchesUrbanSeed(artist)) return 0;
  if (ON_BRAND_HINT.test(`${title} ${artist}`)) return 1;
  return 2;
}
