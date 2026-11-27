/** Pure ad-gate helpers (no UI / no Supabase). Testable without RN. */

/** Access window after completing the simulated ad. */
export const AD_ACCESS_WINDOW_MS = 24 * 60 * 60 * 1000;

/** Simulated ad duration shown in the gate screen. */
export const AD_DURATION_MS = 20_000;

/**
 * Returns true when `lastAdWatchedAt` is within the access window relative to `now`.
 * Null / invalid timestamps → no access.
 */
export function hasValidAccess(
  lastAdWatchedAt: string | null | undefined,
  now: Date = new Date(),
  windowMs: number = AD_ACCESS_WINDOW_MS,
): boolean {
  if (!lastAdWatchedAt) return false;
  const watchedMs = Date.parse(lastAdWatchedAt);
  if (Number.isNaN(watchedMs)) return false;
  return now.getTime() - watchedMs < windowMs;
}

/** Milliseconds remaining in the access window; 0 if expired / missing. */
export function msUntilAccessExpires(
  lastAdWatchedAt: string | null | undefined,
  now: Date = new Date(),
  windowMs: number = AD_ACCESS_WINDOW_MS,
): number {
  if (!lastAdWatchedAt) return 0;
  const watchedMs = Date.parse(lastAdWatchedAt);
  if (Number.isNaN(watchedMs)) return 0;
  return Math.max(0, watchedMs + windowMs - now.getTime());
}

/** Human-readable remaining access for profile UI (es). */
export function formatAccessRemaining(msRemaining: number): string {
  if (msRemaining <= 0) return 'Acceso expirado';
  const totalMinutes = Math.ceil(msRemaining / 60_000);
  if (totalMinutes < 60) {
    return totalMinutes === 1 ? '1 minuto restante' : `${totalMinutes} minutos restantes`;
  }
  const hours = Math.floor(totalMinutes / 60);
  const minutes = totalMinutes % 60;
  if (minutes === 0) {
    return hours === 1 ? '1 hora restante' : `${hours} horas restantes`;
  }
  return `${hours} h ${minutes} min restantes`;
}
