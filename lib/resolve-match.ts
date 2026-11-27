/** Pure YouTube search ranking helpers (no network / Supabase). */

export type MatchableSearchHit = {
  title: string;
  channelTitle: string;
};

function normalizeTokens(value: string): string[] {
  return value
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/[^a-z0-9áéíóúüñ\s]/gi, ' ')
    .split(/\s+/)
    .filter((t) => t.length > 2);
}

/** Score how well a YouTube hit matches the requested title+artist. */
export function scoreSearchMatch(
  result: MatchableSearchHit,
  title: string,
  artist: string,
): number {
  const hay = `${result.title} ${result.channelTitle}`.toLowerCase();
  let score = 0;
  for (const token of normalizeTokens(title)) {
    if (hay.includes(token)) score += 2;
  }
  for (const token of normalizeTokens(artist)) {
    if (hay.includes(token)) score += 3;
  }
  return score;
}

export function pickBestSearchMatch<T extends MatchableSearchHit>(
  results: T[],
  title: string,
  artist: string,
): T | null {
  if (results.length === 0) return null;

  let best = results[0]!;
  let bestScore = scoreSearchMatch(best, title, artist);

  for (let i = 1; i < results.length; i += 1) {
    const candidate = results[i]!;
    const score = scoreSearchMatch(candidate, title, artist);
    if (score > bestScore) {
      best = candidate;
      bestScore = score;
    }
  }

  if (bestScore < 2) return null;
  return best;
}
