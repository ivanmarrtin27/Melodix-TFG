import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/melodix_colors.dart';
import '../music/home_catalog.dart';
import '../music/models/deezer_models.dart';
import '../music/music_providers.dart';
import '../music/resolve_playback.dart';
import '../player/mini_player.dart';
import '../player/player_queue_controller.dart';
import '../player/youtube_iframe_bridge.dart';
import '../shell/now_playing_stub.dart';
import 'widgets/home_album_rail.dart';
import 'widgets/home_artist_rail.dart';
import 'widgets/home_header.dart';
import 'widgets/home_hero.dart';
import 'widgets/home_top_list.dart';
import 'widgets/home_track_rail.dart';
import 'widgets/section_fade_in.dart';

/// F4 urban Home — Deezer covers/charts; F5 tap → resolve → IFrame.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _playTracks(
    WidgetRef ref,
    BuildContext context,
    List<DeezerChartTrack> tracks, {
    required int startIndex,
  }) {
    if (tracks.isEmpty) return;
    final items = tracks
        .map(
          (t) => CatalogPlayItem(
            title: t.title,
            artist: t.artist,
            coverUrl: t.coverUrl,
          ),
        )
        .toList(growable: false);

    ref.read(playerQueueControllerProvider.notifier).playCatalogItems(
          items,
          startIndex: startIndex,
        );
    _toast(context, 'Resolviendo en YouTube…');
  }

  void _playAlbum(
    WidgetRef ref,
    BuildContext context,
    DeezerAlbumHit album,
  ) {
    ref.read(playerQueueControllerProvider.notifier).playCatalogItems(
      [
        CatalogPlayItem(
          title: album.title,
          artist: album.artist,
          coverUrl: album.coverUrl,
        ),
      ],
      startIndex: 0,
    );
    _toast(context, 'Resolviendo álbum en YouTube…');
  }

  void _selectArtist(
    WidgetRef ref,
    BuildContext context,
    DeezerArtistHit artist,
  ) {
    ref.read(playerQueueControllerProvider.notifier).playCatalogItems(
      [
        CatalogPlayItem(
          title: artist.name,
          artist: artist.name,
          coverUrl: artist.imageUrl,
        ),
      ],
      startIndex: 0,
    );
    _toast(context, 'Buscando a ${artist.name} en YouTube…');
  }

  void _toast(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: MelodixColors.elevated,
        duration: const Duration(milliseconds: 1400),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 120),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCatalog = ref.watch(homeCatalogProvider);
    final nowPlaying = ref.watch(nowPlayingStubProvider);
    final hasVideo = (nowPlaying?.youtubeVideoId ?? '').isNotEmpty;
    final fullOpen = ref.watch(playerUiOpenProvider);
    final bottomClearance = hasVideo && !fullOpen
        ? MiniPlayer.chromeHeight + MiniPlayer.embedHeight + 24
        : MiniPlayer.chromeHeight + 24;

    return Scaffold(
      key: const ValueKey('home_screen'),
      backgroundColor: MelodixColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF16090C),
              MelodixColors.background,
              MelodixColors.background,
            ],
            stops: [0.0, 0.28, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: asyncCatalog.when(
            loading: () => _HomeLoading(bottomClearance: bottomClearance),
            error: (error, _) => _HomeError(
              message: error.toString().contains('TimeoutException')
                  ? 'Tiempo de espera agotado al cargar el catálogo.'
                  : 'No se pudo cargar el catálogo urbano.',
              onRetry: () => ref.invalidate(homeCatalogProvider),
              bottomClearance: bottomClearance,
            ),
            data: (catalog) => _HomeBody(
              catalog: catalog,
              bottomClearance: bottomClearance,
              onRefresh: () async {
                ref.invalidate(homeCatalogProvider);
                await ref.read(homeCatalogProvider.future);
              },
              onTrackTap: (tracks, index) =>
                  _playTracks(ref, context, tracks, startIndex: index),
              onAlbumTap: (a) => _playAlbum(ref, context, a),
              onArtistTap: (a) => _selectArtist(ref, context, a),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({
    required this.catalog,
    required this.bottomClearance,
    required this.onRefresh,
    required this.onTrackTap,
    required this.onAlbumTap,
    required this.onArtistTap,
  });

  final HomeCatalog catalog;
  final double bottomClearance;
  final Future<void> Function() onRefresh;
  final void Function(List<DeezerChartTrack> tracks, int index) onTrackTap;
  final ValueChanged<DeezerAlbumHit> onAlbumTap;
  final ValueChanged<DeezerArtistHit> onArtistTap;

  bool get _isEmpty =>
      catalog.forYouReleases.isEmpty &&
      catalog.urbanTracks.isEmpty &&
      catalog.urbanAlbums.isEmpty &&
      catalog.artists.isEmpty &&
      catalog.top50Tracks.isEmpty;

  @override
  Widget build(BuildContext context) {
    if (_isEmpty) {
      return RefreshIndicator(
        color: MelodixColors.accent,
        backgroundColor: MelodixColors.elevated,
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: bottomClearance),
          children: const [
            HomeHeader(),
            SizedBox(height: 48),
            _EmptyCatalog(),
          ],
        ),
      );
    }

    final hero = catalog.heroAlbum;
    final topSlice = catalog.top50Tracks.isNotEmpty
        ? catalog.top50Tracks
        : catalog.topTracks;

    return RefreshIndicator(
      color: MelodixColors.accent,
      backgroundColor: MelodixColors.elevated,
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          const SliverToBoxAdapter(child: HomeHeader()),
          if (hero != null)
            SliverToBoxAdapter(
              child: SectionFadeIn(
                delay: const Duration(milliseconds: 40),
                child: HomeHero(
                  album: hero,
                  onPlay: () => onAlbumTap(hero),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: SectionFadeIn(
              delay: const Duration(milliseconds: 90),
              child: HomeAlbumRail(
                title: 'Para ti · urbano',
                subtitle: 'Álbumes, singles y EPs del panorama',
                albums: catalog.forYouReleases.isNotEmpty
                    ? catalog.forYouReleases
                    : catalog.urbanAlbums,
                onAlbumTap: onAlbumTap,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SectionFadeIn(
              delay: const Duration(milliseconds: 140),
              child: HomeAlbumRail(
                title: 'Novedades',
                subtitle: 'Álbumes, singles y EPs frescos (Deezer)',
                albums: catalog.urbanAlbums,
                onAlbumTap: onAlbumTap,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SectionFadeIn(
              delay: const Duration(milliseconds: 180),
              child: HomeArtistRail(
                artists: catalog.artists,
                onArtistTap: onArtistTap,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SectionFadeIn(
              delay: const Duration(milliseconds: 220),
              child: HomeTopList(
                title: 'Top urbano',
                subtitle: 'Charts y seeds ES / LATAM',
                tracks: topSlice,
                onTrackTap: (t) {
                  final i = topSlice.indexOf(t);
                  onTrackTap(topSlice, i < 0 ? 0 : i);
                },
                collapsedCount: 5,
                maxItems: 50,
              ),
            ),
          ),
          if (catalog.topTracks.isNotEmpty || catalog.urbanTracks.isNotEmpty)
            SliverToBoxAdapter(
              child: SectionFadeIn(
                delay: const Duration(milliseconds: 260),
                child: HomeTrackRail(
                  title: 'Más escuchado',
                  subtitle: 'Selección del panorama',
                  tracks: catalog.topTracks.isNotEmpty
                      ? catalog.topTracks
                      : catalog.urbanTracks,
                  onTrackTap: (t) {
                    final list = catalog.topTracks.isNotEmpty
                        ? catalog.topTracks
                        : catalog.urbanTracks;
                    final i = list.indexOf(t);
                    onTrackTap(list, i < 0 ? 0 : i);
                  },
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: SizedBox(height: bottomClearance),
          ),
        ],
      ),
    );
  }
}

class _HomeLoading extends StatelessWidget {
  const _HomeLoading({required this.bottomClearance});

  final double bottomClearance;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.only(bottom: bottomClearance),
      children: const [
        HomeHeader(),
        SizedBox(height: 16),
        _SkeletonBlock(height: 168, margin: EdgeInsets.symmetric(horizontal: 20)),
        SizedBox(height: 28),
        _SkeletonBlock(height: 20, margin: EdgeInsets.fromLTRB(20, 0, 120, 0)),
        SizedBox(height: 14),
        _SkeletonRail(),
        SizedBox(height: 28),
        _SkeletonBlock(height: 20, margin: EdgeInsets.fromLTRB(20, 0, 140, 0)),
        SizedBox(height: 14),
        _SkeletonRail(),
        SizedBox(height: 32),
        Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: MelodixColors.accent,
            ),
          ),
        ),
      ],
    );
  }
}

class _SkeletonRail extends StatelessWidget {
  const _SkeletonRail();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: 4,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) =>
            const _SkeletonBlock(height: 132, width: 132),
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.height,
    this.width,
    this.margin = EdgeInsets.zero,
  });

  final double height;
  final double? width;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: MelodixColors.elevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MelodixColors.border),
      ),
    );
  }
}

class _HomeError extends StatelessWidget {
  const _HomeError({
    required this.message,
    required this.onRetry,
    required this.bottomClearance,
  });

  final String message;
  final VoidCallback onRetry;
  final double bottomClearance;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(28, 12, 28, bottomClearance),
      children: [
        const HomeHeader(),
        const SizedBox(height: 64),
        const Icon(Icons.wifi_off_rounded, color: MelodixColors.muted, size: 40),
        const SizedBox(height: 16),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: MelodixColors.text,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Comprueba la conexión e inténtalo de nuevo.',
          textAlign: TextAlign.center,
          style: TextStyle(color: MelodixColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 24),
        Center(
          child: FilledButton(
            onPressed: onRetry,
            style: FilledButton.styleFrom(
              backgroundColor: MelodixColors.accent,
              foregroundColor: MelodixColors.text,
            ),
            child: const Text('Reintentar'),
          ),
        ),
      ],
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          Icon(Icons.library_music_outlined, color: MelodixColors.muted, size: 40),
          SizedBox(height: 16),
          Text(
            'Sin catálogo por ahora',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: MelodixColors.text,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Desliza hacia abajo para actualizar el panorama urbano.',
            textAlign: TextAlign.center,
            style: TextStyle(color: MelodixColors.muted, fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }
}
