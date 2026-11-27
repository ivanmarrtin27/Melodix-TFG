import { useRouter } from 'expo-router';
import { useEffect, useRef, useState } from 'react';
import { Pressable, Text, View } from 'react-native';

import { colors, fonts, radii, spacing } from '@/constants/theme';
import { useAuth } from '@/contexts/AuthContext';

/** Empty ad-gate: auto-OK stub with shell colors. */
export default function AdGateScreen() {
  const { replace } = useRouter();
  const { markAdWatched, hasAdAccess } = useAuth();
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const started = useRef(false);

  useEffect(() => {
    if (hasAdAccess) {
      replace('/(tabs)');
    }
  }, [hasAdAccess, replace]);

  useEffect(() => {
    if (started.current || hasAdAccess) return;
    started.current = true;
    void (async () => {
      setBusy(true);
      const { error: markError } = await markAdWatched();
      setBusy(false);
      if (markError) {
        started.current = false;
        setError(markError);
      }
    })();
  }, [hasAdAccess, markAdWatched]);

  async function onOk() {
    setBusy(true);
    setError(null);
    const { error: markError } = await markAdWatched();
    setBusy(false);
    if (markError) {
      setError(markError);
      return;
    }
    replace('/(tabs)');
  }

  return (
    <View
      style={{
        flex: 1,
        backgroundColor: colors.background,
        justifyContent: 'center',
        alignItems: 'center',
        gap: spacing.lg,
        paddingHorizontal: spacing['2xl'],
      }}
    >
      <Text
        style={{
          color: colors.text,
          fontFamily: fonts.semibold,
          fontSize: 18,
        }}
      >
        Ad gate
      </Text>
      {error ? (
        <Text style={{ color: colors.accentSoft, textAlign: 'center' }}>
          {error}
        </Text>
      ) : null}
      <Pressable
        onPress={() => void onOk()}
        disabled={busy}
        style={{
          backgroundColor: colors.accent,
          paddingVertical: 12,
          paddingHorizontal: 28,
          borderRadius: radii.md,
          opacity: busy ? 0.6 : 1,
        }}
      >
        <Text
          style={{
            color: colors.text,
            fontFamily: fonts.semibold,
            fontSize: 16,
          }}
        >
          {busy ? '…' : 'OK'}
        </Text>
      </Pressable>
    </View>
  );
}
