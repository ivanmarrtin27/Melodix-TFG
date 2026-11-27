import {
  AD_ACCESS_WINDOW_MS,
  formatAccessRemaining,
  hasValidAccess,
  msUntilAccessExpires,
} from '@/lib/ad-gate';

describe('hasValidAccess', () => {
  const now = new Date('2026-11-27T12:00:00.000Z');

  it('returns false for null / undefined / invalid', () => {
    expect(hasValidAccess(null, now)).toBe(false);
    expect(hasValidAccess(undefined, now)).toBe(false);
    expect(hasValidAccess('not-a-date', now)).toBe(false);
  });

  it('returns true within the 24 h window', () => {
    const watched = new Date(now.getTime() - 60 * 60 * 1000).toISOString();
    expect(hasValidAccess(watched, now)).toBe(true);
  });

  it('returns false when the window has expired', () => {
    const watched = new Date(now.getTime() - AD_ACCESS_WINDOW_MS).toISOString();
    expect(hasValidAccess(watched, now)).toBe(false);
  });
});

describe('msUntilAccessExpires', () => {
  const now = new Date('2026-11-27T12:00:00.000Z');

  it('returns 0 when missing or expired', () => {
    expect(msUntilAccessExpires(null, now)).toBe(0);
    const expired = new Date(now.getTime() - AD_ACCESS_WINDOW_MS - 1).toISOString();
    expect(msUntilAccessExpires(expired, now)).toBe(0);
  });

  it('returns remaining ms inside the window', () => {
    const watched = new Date(now.getTime() - 2 * 60 * 60 * 1000).toISOString();
    expect(msUntilAccessExpires(watched, now)).toBe(22 * 60 * 60 * 1000);
  });
});

describe('formatAccessRemaining', () => {
  it('formats expired / minutes / hours', () => {
    expect(formatAccessRemaining(0)).toBe('Acceso expirado');
    expect(formatAccessRemaining(60_000)).toBe('1 minuto restante');
    expect(formatAccessRemaining(5 * 60_000)).toBe('5 minutos restantes');
    expect(formatAccessRemaining(60 * 60_000)).toBe('1 hora restante');
    expect(formatAccessRemaining(2 * 60 * 60_000)).toBe('2 horas restantes');
    expect(formatAccessRemaining(90 * 60_000)).toBe('1 h 30 min restantes');
  });
});
