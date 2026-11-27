import { type Session, type User } from '@supabase/supabase-js';
import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from 'react';

import { hasValidAccess } from '@/lib/ad-gate';
import { mapAuthError } from '@/lib/auth-errors';
import {
  clearGuestAdWatchedAt,
  readGuestAdWatchedAt,
  readGuestMode,
  writeGuestAdWatchedAt,
  writeGuestMode,
} from '@/lib/guest-storage';
import { isSupabaseConfigured, supabase } from '@/lib/supabase';
import type { Profile } from '@/types/database';

type AuthContextValue = {
  session: Session | null;
  user: User | null;
  profile: Profile | null;
  isLoading: boolean;
  isProfileLoading: boolean;
  isConfigured: boolean;
  /** True when browsing without a Supabase account. */
  isGuest: boolean;
  /** True with a real session or guest mode. */
  canBrowse: boolean;
  /** True when profile/guest ad timestamp is within 24 h. */
  hasAdAccess: boolean;
  /** Effective ad timestamp (profile for users, AsyncStorage for guests). */
  lastAdWatchedAt: string | null;
  signIn: (email: string, password: string) => Promise<{ error: string | null }>;
  signUp: (
    email: string,
    password: string,
    displayName?: string,
  ) => Promise<{ error: string | null }>;
  signOut: () => Promise<{ error: string | null }>;
  /** Enter guest mode (AsyncStorage) without Supabase auth. */
  enterGuestMode: () => Promise<void>;
  /** Clear guest flag (and local ad stamp) so auth screens are reachable. */
  exitGuestMode: () => Promise<void>;
  refreshProfile: () => Promise<void>;
  /** Calls RPC mark_ad_watched() or writes local guest timestamp. */
  markAdWatched: () => Promise<{ error: string | null }>;
};

const AuthContext = createContext<AuthContextValue | undefined>(undefined);

async function fetchProfile(userId: string): Promise<Profile | null> {
  const { data, error } = await supabase
    .from('profiles')
    .select('*')
    .eq('id', userId)
    .maybeSingle();

  if (error) {
    console.warn('[auth] profile fetch failed', error.message);
    return null;
  }
  return data;
}

export function AuthProvider({ children }: { children: ReactNode }) {
  const [session, setSession] = useState<Session | null>(null);
  const [profile, setProfile] = useState<Profile | null>(null);
  const [isAuthLoading, setIsAuthLoading] = useState(true);
  const [isGuestLoading, setIsGuestLoading] = useState(true);
  const [isProfileLoading, setIsProfileLoading] = useState(false);
  const [isGuest, setIsGuest] = useState(false);
  const [guestLastAdWatchedAt, setGuestLastAdWatchedAt] = useState<string | null>(
    null,
  );

  const isLoading = isAuthLoading || isGuestLoading;

  const refreshProfile = useCallback(async () => {
    const userId = session?.user?.id;
    if (!userId) {
      setProfile(null);
      return;
    }
    setIsProfileLoading(true);
    const next = await fetchProfile(userId);
    setProfile(next);
    setIsProfileLoading(false);
  }, [session?.user?.id]);

  useEffect(() => {
    let mounted = true;
    (async () => {
      try {
        const [guest, adAt] = await Promise.all([
          readGuestMode(),
          readGuestAdWatchedAt(),
        ]);
        if (!mounted) return;
        setIsGuest(guest);
        setGuestLastAdWatchedAt(adAt);
      } finally {
        if (mounted) setIsGuestLoading(false);
      }
    })();
    return () => {
      mounted = false;
    };
  }, []);

  useEffect(() => {
    if (!isSupabaseConfigured) {
      setIsAuthLoading(false);
      return;
    }

    let mounted = true;

    supabase.auth.getSession().then(({ data }) => {
      if (!mounted) return;
      setSession(data.session);
      if (data.session?.user?.id) {
        setIsProfileLoading(true);
      }
      setIsAuthLoading(false);
    });

    const { data: subscription } = supabase.auth.onAuthStateChange((_event, nextSession) => {
      setSession(nextSession);
      if (nextSession?.user?.id) {
        setIsProfileLoading(true);
      } else {
        setProfile(null);
        setIsProfileLoading(false);
      }
      setIsAuthLoading(false);
    });

    return () => {
      mounted = false;
      subscription.subscription.unsubscribe();
    };
  }, []);

  useEffect(() => {
    if (!session?.user?.id) {
      setProfile(null);
      setIsProfileLoading(false);
      return;
    }
    let cancelled = false;
    setIsProfileLoading(true);
    fetchProfile(session.user.id).then((next) => {
      if (!cancelled) {
        setProfile(next);
        setIsProfileLoading(false);
      }
    });
    return () => {
      cancelled = true;
    };
  }, [session?.user?.id]);

  // Real session wins: drop guest flag so auth and guest never overlap.
  useEffect(() => {
    if (!session?.user?.id || !isGuest) return;
    let cancelled = false;
    (async () => {
      await writeGuestMode(false);
      if (!cancelled) setIsGuest(false);
    })();
    return () => {
      cancelled = true;
    };
  }, [session?.user?.id, isGuest]);

  const enterGuestMode = useCallback(async () => {
    await writeGuestMode(true);
    setIsGuest(true);
  }, []);

  const exitGuestMode = useCallback(async () => {
    await writeGuestMode(false);
    await clearGuestAdWatchedAt();
    setIsGuest(false);
    setGuestLastAdWatchedAt(null);
  }, []);

  const signIn = useCallback(async (email: string, password: string) => {
    if (!isSupabaseConfigured) {
      return { error: 'Supabase no está configurado. Revisa tu fichero .env.' };
    }
    const { error } = await supabase.auth.signInWithPassword({
      email: email.trim(),
      password,
    });
    if (!error) {
      await writeGuestMode(false);
      setIsGuest(false);
    }
    return { error: error ? mapAuthError(error.message) : null };
  }, []);

  const signUp = useCallback(
    async (email: string, password: string, displayName?: string) => {
      if (!isSupabaseConfigured) {
        return { error: 'Supabase no está configurado. Revisa tu fichero .env.' };
      }
      const trimmedName = displayName?.trim();
      const { data, error } = await supabase.auth.signUp({
        email: email.trim(),
        password,
        options: {
          data: trimmedName ? { display_name: trimmedName } : undefined,
        },
      });
      if (error) {
        return { error: mapAuthError(error.message) };
      }
      if (data.session) {
        await writeGuestMode(false);
        setIsGuest(false);
      }
      // If email confirmations are enabled, session may be null until confirmed.
      if (!data.session) {
        return {
          error:
            'Cuenta creada. Si no entras automáticamente, confirma el email o desactiva la confirmación en el Dashboard de Auth (desarrollo).',
        };
      }
      return { error: null };
    },
    [],
  );

  const signOut = useCallback(async () => {
    if (isGuest && !session) {
      await exitGuestMode();
      return { error: null };
    }
    const { error } = await supabase.auth.signOut();
    if (!error) {
      await writeGuestMode(false);
      setIsGuest(false);
    }
    return { error: error ? mapAuthError(error.message) : null };
  }, [isGuest, session, exitGuestMode]);

  const markAdWatched = useCallback(async () => {
    if (isGuest && !session) {
      const timestamp = new Date().toISOString();
      await writeGuestAdWatchedAt(timestamp);
      setGuestLastAdWatchedAt(timestamp);
      return { error: null };
    }
    if (!isSupabaseConfigured) {
      return { error: 'Supabase no está configurado. Revisa tu fichero .env.' };
    }
    const { data, error } = await supabase.rpc('mark_ad_watched');
    if (error) {
      console.warn('[ad-gate] mark_ad_watched failed', error.message);
      return { error: 'No se pudo registrar el anuncio. Inténtalo de nuevo.' };
    }
    const timestamp = typeof data === 'string' ? data : null;
    setProfile((prev) =>
      prev
        ? { ...prev, last_ad_watched_at: timestamp }
        : prev,
    );
    // Refresh full row so updated_at / consistency stay aligned with server.
    const userId = session?.user?.id;
    if (userId) {
      const next = await fetchProfile(userId);
      if (next) setProfile(next);
    }
    return { error: null };
  }, [session?.user?.id, isGuest, session]);

  const lastAdWatchedAt = useMemo(() => {
    if (session) return profile?.last_ad_watched_at ?? null;
    if (isGuest) return guestLastAdWatchedAt;
    return null;
  }, [session, profile?.last_ad_watched_at, isGuest, guestLastAdWatchedAt]);

  const hasAdAccess = useMemo(
    () => hasValidAccess(lastAdWatchedAt),
    [lastAdWatchedAt],
  );

  const canBrowse = !!session || isGuest;

  const value = useMemo<AuthContextValue>(
    () => ({
      session,
      user: session?.user ?? null,
      profile,
      isLoading,
      isProfileLoading,
      isConfigured: isSupabaseConfigured,
      isGuest,
      canBrowse,
      hasAdAccess,
      lastAdWatchedAt,
      signIn,
      signUp,
      signOut,
      enterGuestMode,
      exitGuestMode,
      refreshProfile,
      markAdWatched,
    }),
    [
      session,
      profile,
      isLoading,
      isProfileLoading,
      isGuest,
      canBrowse,
      hasAdAccess,
      lastAdWatchedAt,
      signIn,
      signUp,
      signOut,
      enterGuestMode,
      exitGuestMode,
      refreshProfile,
      markAdWatched,
    ],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error('useAuth must be used within AuthProvider');
  }
  return ctx;
}
