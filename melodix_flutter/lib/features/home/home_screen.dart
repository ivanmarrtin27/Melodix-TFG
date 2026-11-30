import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/melodix_colors.dart';
import '../music/home_catalog.dart';
import '../music/models/deezer_models.dart';
import '../music/music_providers.dart';
import '../shell/now_playing_stub.dart';
import 'widgets/home_album_rail.dart';
import 'widgets/home_artist_rail.dart';
import 'widgets/home_header.dart';
import 'widgets/home_hero.dart';
import 'widgets/home_top_list.dart';
import 'widgets/home_track_rail.dart';
import 'widgets/section_fade_in.dart';

/// F4 urban Home — Deezer covers/charts wired to UI. Playback chrome → F5.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// Space for mini-player (64) + breathing room above the tab bar.
  static const _bottomClearance = 80.0;

  void _selectTrack(WidgetRef ref, BuildContext context, DeezerChartTrack track) {
    ref.read(nowPlayingStubProvider.notifier).select(
          NowPlayingStub(
            title: track.title,
            artist: track.artist,
            coverUrl: track.coverUrl,
            sourceId: track.id,
          ),
        );
    _toastReady(context);
  }

  void _selectAlbum(WidgetRef ref, BuildContext context, DeezerAlbumHit album) {
    ref.read(nowPlayingStubProvider.notifier).select(
          NowPlayingStub(
            title: album.title,
            artist: album.artist,
            coverUrl: album.coverUrl,
            sourceId: album.id,
          ),
        );
    _toastReady(context);
  }

  void _selectArtist(
    WidgetRef ref,
    BuildContext context,
    DeezerArtistHit artist,
  ) {
    ref.read(nowPlayingStubProvider.notifier).select(
          NowPlayingStub(
            title: artist.name,
            artist: 'Artista',
            coverUrl: artist.imageUrl,
            sourceId: artist.id,
          ),
        );
    _toastReady(context, message: 'Player completo en F5');
  }

  void _toastReady(
    BuildContext context, {
    String message = 'Listo en el mini-player · reproducción en F5',
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: MelodixColors.elevated,
        duration: const Duration(milliseconds: 1600),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCatalog = ref.watch(homeCatalogProvider);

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
            loading: () => const _HomeLoading(),
            error: (error, _) => _HomeError(
              message: 'No se pudo cargar el catálogo urbano.',
              onRetry: () => ref.invalidate(homeCatalogProvider),
            ),
            data: (catalog) => _HomeBody(
              catalog: catalog,
              onRefresh: () async {
                ref.invalidate(homeCatalogProvider);
                await ref.read(homeCatalogProvider.future);
              },
              onTrackTap: (t) => _selectTrack(ref, context, t),
              onAlbumTap: (a) => _selectAlbum(ref, context, a),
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
    required this.onRefresh,
    required this.onTrackTap,
    required this.onAlbumTap,
    required this.onArtistTap,
  });

  final HomeCatalog catalog;
  final Future<void> Function() onRefresh;
  final ValueChanged<DeezerChartTrack> onTrackTap;
  final ValueChanged<DeezerAlbumHit> onAlbumTap;
  final ValueChanged<DeezerArtistHit> onArtistTap;

  bool get _isEmpty =>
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
          padding: const EdgeInsets.only(bottom: HomeScreen._bottomClearance),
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
              child: HomeTrackRail(
                title: 'Para ti · urbano',
                subtitle: 'Lo más pegado ahora',
                tracks: catalog.urbanTracks,
                onTrackTap: onTrackTap,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SectionFadeIn(
              delay: const Duration(milliseconds: 140),
              child: HomeAlbumRail(
                title: 'Novedades',
                subtitle: 'Urbano, latino y lo fresco de esta semana',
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
                onTrackTap: onTrackTap,
                maxItems: 15,
              ),
            ),
          ),
          if (catalog.topTracks.isNotEmpty)
            SliverToBoxAdapter(
              child: SectionFadeIn(
                delay: const Duration(milliseconds: 260),
                child: HomeTrackRail(
                  title: 'Más escuchado',
                  subtitle: 'Selección del panorama',
                  tracks: catalog.topTracks,
                  onTrackTap: onTrackTap,
                ),
              ),
            ),
          const SliverToBoxAdapter(
            child: SizedBox(height: HomeScreen._bottomClearance),
          ),
        ],
      ),
    );
  }
}

class _HomeLoading extends StatelessWidget {
  const _HomeLoading();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: HomeScreen._bottomClearance),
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
  const _HomeError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(28, 12, 28, HomeScreen._bottomClearance),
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
