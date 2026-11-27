import { useRouter } from 'expo-router';
import { useCallback, useEffect, useState } from 'react';
import {
  ActivityIndicator,
  Alert,
  RefreshControl,
  ScrollView,
  Text,
  View,
} from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { AlbumRow } from '@/components/home/AlbumRow';
import { ArtistRow } from '@/components/home/ArtistRow';
import { HomeHeader } from '@/components/home/HomeHeader';
import { QueueRecents } from '@/components/home/QueueRecents';
import { QuickAccess } from '@/components/home/QuickAccess';
import { Top50Section } from '@/components/home/Top50Section';
import { TrackRow } from '@/components/home/TrackRow';
import { UrbanHero } from '@/components/home/UrbanHero';
import { tabSceneBottomInset } from '@/constants/layout';
import { colors, fonts, spacing } from '@/constants/theme';
import { useAuth } from '@/contexts/AuthContext';
import type { DeezerAlbumHit, DeezerChartTrack } from '@/lib/deezer';
import {
  EMPTY_HOME_CATALOG,
  fetchHomeCatalog,
  type HomeCatalog,
} from '@/lib/home-catalog';
import { playCatalogAlbum, playCatalogTracks } from '@/lib/play-catalog';
import {
  selectHasQueue,
  usePlayerStore,
} from '@/stores/playerStore';

function showPlayError(message: string) {
  Alert.alert('No se pudo reproducir', message);
}

export default function HomeScreen() {
  const insets = useSafeAreaInsets();
  const { push, replace } = useRouter();
  const { isGuest, user, profile, exitGuestMode } = useAuth();

  const hasQueue = usePlayerStore(selectHasQueue);
  const queue = usePlayerStore((s) => s.queue);
  const currentIndex = usePlayerStore((s) => s.currentIndex);
  const playTrackAt = usePlayerStore((s) => s.playTrackAt);
  const setUiMode = usePlayerStore((s) => s.setUiMode);

  const [catalog, setCatalog] = useState<HomeCatalog>(EMPTY_HOME_CATALOG);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [busyKey, setBusyKey] = useState<string | null>(null);

  const displayName =
    profile?.display_name?.trim() ||
    user?.email?.split('@')[0] ||
    (isGuest ? null : null);

  const load = useCallback(async (isRefresh = false) => {
    if (isRefresh) setRefreshing(true);
    else setLoading(true);
    try {
      const data = await fetchHomeCatalog();
      setCatalog(data);
    } catch {
      if (!isRefresh) setCatalog(EMPTY_HOME_CATALOG);
      Alert.alert(
        'Inicio',
        'No se pudo cargar el catálogo. Revisa la conexión.',
      );
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    void load(false);
  }, [load]);

  const withBusy = useCallback(
    async (key: string, work: () => Promise<{ ok: true } | { ok: false; message: string }>) => {
      setBusyKey(key);
      try {
        const result = await work();
        if (!result.ok) showPlayError(result.message);
      } finally {
        setBusyKey(null);
      }
    },
    [],
  );

  const onPlayAlbum = useCallback(
    (album: DeezerAlbumHit) => {
      void withBusy(`album:${album.id}`, () => playCatalogAlbum(album));
    },
    [withBusy],
  );

  const onPlayTrack = useCallback(
    (track: DeezerChartTrack, index: number, list: DeezerChartTrack[]) => {
      void withBusy(`track:${track.id}`, () =>
        playCatalogTracks(list, index),
      );
    },
    [withBusy],
  );

  const onLiked = useCallback(() => {
    if (isGuest || !user) {
      Alert.alert(
        'Inicia sesión',
        'Los me gusta requieren una cuenta Melodix.',
        [
          { text: 'Cancelar', style: 'cancel' },
          {
            text: 'Ir a login',
            onPress: () => {
              void exitGuestMode().then(() => replace('/(auth)/login'));
            },
          },
        ],
      );
      return;
    }
    push('/(tabs)/library/favorites');
  }, [exitGuestMode, isGuest, push, replace, user]);

  const onQueue = useCallback(() => {
    if (!hasQueue) return;
    setUiMode('full');
    push('/player');
  }, [hasQueue, push, setUiMode]);

  const onUrbanMix = useCallback(() => {
    const pool =
      catalog.urbanTracks.length > 0
        ? catalog.urbanTracks
        : catalog.topTracks;
    if (pool.length === 0) {
      showPlayError('Aún no hay novedades urbanas cargadas.');
      return;
    }
    void withBusy('urban-mix', () => playCatalogTracks(pool, 0));
  }, [catalog.topTracks, catalog.urbanTracks, withBusy]);

  const trackBusyId =
    busyKey?.startsWith('track:') ? busyKey.slice('track:'.length) : null;
  const albumBusyId =
    busyKey?.startsWith('album:') ? busyKey.slice('album:'.length) : null;

  const bottomPad = tabSceneBottomInset(insets.bottom, hasQueue);

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <ScrollView
        contentInsetAdjustmentBehavior="automatic"
        refreshControl={
          <RefreshControl
            refreshing={refreshing}
            onRefresh={() => void load(true)}
            tintColor={colors.accent}
            colors={[colors.accent]}
          />
        }
        contentContainerStyle={{
          paddingTop: Math.max(insets.top, 8),
          paddingBottom: bottomPad + 16,
        }}
      >
        <HomeHeader displayName={displayName} />

        <QuickAccess
          onLiked={onLiked}
          onQueue={onQueue}
          onUrbanMix={onUrbanMix}
          hasQueue={hasQueue}
          urbanBusy={busyKey === 'urban-mix'}
        />

        <UrbanHero
          album={catalog.heroAlbum}
          loading={loading}
          busy={busyKey === `album:${catalog.heroAlbum?.id ?? ''}`}
          onPlay={onPlayAlbum}
        />

        <AlbumRow
          title="Novedades urbanas"
          subtitle="Quevedo, Bad Bunny, Eladio y más"
          albums={catalog.urbanAlbums}
          busyId={albumBusyId}
          onPressAlbum={onPlayAlbum}
        />

        <QueueRecents
          tracks={queue}
          currentIndex={currentIndex}
          onPressTrack={(index) => {
            playTrackAt(index, true);
            setUiMode('mini');
          }}
        />

        <TrackRow
          title="Top urbano"
          subtitle="Mismo pool seed · sin chart genérico"
          tracks={catalog.topTracks}
          busyId={trackBusyId}
          onPressTrack={(track, index) =>
            onPlayTrack(track, index, catalog.topTracks)
          }
        />

        <ArtistRow artists={catalog.artists} />

        <Top50Section
          tracks={catalog.top50Tracks}
          busyId={trackBusyId}
          onPressTrack={(track, index) =>
            onPlayTrack(track, index, catalog.top50Tracks)
          }
        />

        {loading ? (
          <View
            style={{
              paddingVertical: spacing['3xl'],
              alignItems: 'center',
              gap: 8,
            }}
          >
            <ActivityIndicator color={colors.accent} />
            <Text
              style={{
                color: colors.muted,
                fontFamily: fonts.regular,
                fontSize: 13,
              }}
            >
              Cargando urbano…
            </Text>
          </View>
        ) : null}

        {!loading &&
        catalog.urbanAlbums.length === 0 &&
        catalog.urbanTracks.length === 0 ? (
          <Text
            style={{
              marginTop: spacing['2xl'],
              paddingHorizontal: spacing.screenX,
              color: colors.muted,
              fontFamily: fonts.regular,
              fontSize: 14,
            }}
          >
            Sin novedades ahora. Desliza hacia abajo para reintentar.
          </Text>
        ) : null}
      </ScrollView>
    </View>
  );
}
