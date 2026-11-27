/** Pure time-of-day greeting helpers (es). Testable without RN. */

export type DayPart = 'morning' | 'afternoon' | 'evening';

/** Morning 5–11, afternoon 12–19, evening 20–4. */
export function getDayPart(now: Date = new Date()): DayPart {
  const hour = now.getHours();
  if (hour >= 5 && hour < 12) return 'morning';
  if (hour >= 12 && hour < 20) return 'afternoon';
  return 'evening';
}

/** Spanish greeting for the current (or given) local time. */
export function getTimeGreeting(now: Date = new Date()): string {
  switch (getDayPart(now)) {
    case 'morning':
      return 'Buenos días';
    case 'afternoon':
      return 'Buenas tardes';
    case 'evening':
      return 'Buenas noches';
  }
}

/** Short Home subtitle under the greeting (Melodix-Web eyebrow). */
export function getGreetingSubtitle(now: Date = new Date()): string {
  switch (getDayPart(now)) {
    case 'morning':
      return 'Encuentra tu banda sonora de la mañana';
    case 'afternoon':
      return 'Encuentra tu banda sonora de la tarde';
    case 'evening':
      return 'Encuentra tu banda sonora de la noche';
  }
}

/** Initials for avatar: first letters of up to two words, else first email char. */
export function getInitials(nameOrEmail: string): string {
  const trimmed = nameOrEmail.trim();
  if (!trimmed) return '?';

  if (trimmed.includes('@')) {
    const local = trimmed.split('@')[0] ?? trimmed;
    return local.slice(0, 2).toUpperCase();
  }

  const parts = trimmed.split(/\s+/).filter(Boolean);
  if (parts.length === 1) {
    return (parts[0] ?? '?').slice(0, 2).toUpperCase();
  }
  const first = parts[0]?.[0] ?? '';
  const second = parts[1]?.[0] ?? '';
  return `${first}${second}`.toUpperCase();
}
