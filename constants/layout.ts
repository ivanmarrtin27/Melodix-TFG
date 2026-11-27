/**
 * Floating dock metrics — aligned with Melodix-Web `tokens.css` / `shell.css`.
 *
 * Web:
 *   --dock-nav-block: 3.25rem
 *   --dock-mini-block: 3.35rem
 *   --dock-gap: 0.3rem
 *   --dock-bottom-inset: 0.75rem
 *   horizontal gutter: 1rem · max-width: 28rem
 */

/** Floating tab pill height (icon+label row + padding). */
export const FLOATING_TAB_PILL_HEIGHT = 52;

/** Slim mini chrome (progress + cover row), without YouTube embed. */
export const MINI_CHROME_HEIGHT = 54;

/** Horizontal inset for floating tab / mini chrome (web `1rem`). */
export const FLOATING_DOCK_GUTTER = 16;

/** Gap between mini chrome and tab pill (web `--dock-gap` ≈ 0.3rem). */
export const FLOATING_DOCK_GAP = 5;

/** Extra lift above home indicator (web `--dock-bottom-inset` 0.75rem). */
export const FLOATING_DOCK_BOTTOM_INSET = 12;

/** Web `.bottom-nav-pill` / `.mini-player-card` `max-width: 28rem`. */
export const FLOATING_DOCK_MAX_WIDTH = 448;

/**
 * Extra bottom padding for tab screens so content clears the floating dock.
 * YouTube legal embed is a corner overlay (not in the dock column), so it does
 * not add to this inset — only mini chrome + pill + safe area.
 *
 * Mirrors web `.pb-dock` / `.pb-dock-with-player`.
 */
export function tabSceneBottomInset(
  safeBottom: number,
  hasQueue: boolean,
): number {
  const base =
    Math.max(safeBottom, 0) +
    FLOATING_DOCK_BOTTOM_INSET +
    FLOATING_TAB_PILL_HEIGHT +
    FLOATING_DOCK_GUTTER;
  if (!hasQueue) return base;
  return base + MINI_CHROME_HEIGHT + FLOATING_DOCK_GAP;
}
