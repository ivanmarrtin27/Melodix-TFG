import AsyncStorage from '@react-native-async-storage/async-storage';

/** Persist guest mode without a Supabase session. */
export const GUEST_MODE_KEY = '@melodix/guest_mode';

/** Local 24 h ad-gate timestamp for guests (ISO string). */
export const GUEST_AD_WATCHED_KEY = '@melodix/guest_last_ad_watched_at';

export async function readGuestMode(): Promise<boolean> {
  const value = await AsyncStorage.getItem(GUEST_MODE_KEY);
  return value === '1';
}

export async function writeGuestMode(enabled: boolean): Promise<void> {
  if (enabled) {
    await AsyncStorage.setItem(GUEST_MODE_KEY, '1');
    return;
  }
  await AsyncStorage.removeItem(GUEST_MODE_KEY);
}

export async function readGuestAdWatchedAt(): Promise<string | null> {
  return AsyncStorage.getItem(GUEST_AD_WATCHED_KEY);
}

export async function writeGuestAdWatchedAt(iso: string): Promise<void> {
  await AsyncStorage.setItem(GUEST_AD_WATCHED_KEY, iso);
}

export async function clearGuestAdWatchedAt(): Promise<void> {
  await AsyncStorage.removeItem(GUEST_AD_WATCHED_KEY);
}
