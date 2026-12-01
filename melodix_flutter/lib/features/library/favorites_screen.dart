import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/melodix_colors.dart';
import '../player/mini_player.dart';
import '../player/player_queue_controller.dart';
import '../player/youtube_iframe_bridge.dart';
import '../shell/now_playing_stub.dart';
import 'library_controller.dart';
import 'library_models.dart';
import 'widgets/add_to_playlist_sheet.dart';
import 'widgets/library_track_row.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryControllerProvider);
    final favorites = library.favorites;
    final nowPlaying = ref.watch(nowPlayingStubProvider);
    final hasVideo = (nowPlaying?.youtubeVideoId ?? '').isNotEmpty;
    final fullOpen = ref.watch(playerUiOpenProvider);
    final bottomClearance = hasVideo && !fullOpen
        ? MiniPlayer.chromeHeight + MiniPlayer.embedHeight + 24
        : MiniPlayer.chromeHeight + 24;

    return Scaffold(
      key: const ValueKey('favorites_screen'),
      backgroundColor: MelodixColors.background,
      appBar: AppBar(
        backgroundColor: MelodixColors.background,
        foregroundColor: MelodixColors.text,
        title: const Text('Me gusta'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/library'),
        ),
      ),
      body: !library.favoritesLoaded
          ? const Center(
              child: CircularProgressIndicator(color: MelodixColors.accent),
            )
          : favorites.isEmpty
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(32, 0, 32, bottomClearance),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.favorite_border,
                          size: 48,
                          color: MelodixColors.muted,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Aún no hay favoritos',
                          style: TextStyle(
                            color: MelodixColors.text,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Marca el corazón en Buscar o en el reproductor.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: MelodixColors.muted),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.only(bottom: bottomClearance),
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final item = favorites[index];
                    final track = item.toTrack();
                    return LibraryTrackRow(
                      track: track,
                      isFavorite: true,
                      onTap: () => _playAt(ref, context, favorites, index),
                      onFavorite: () async {
                        final res = await ref
                            .read(libraryControllerProvider.notifier)
                            .toggleFavorite(track);
                        if (!context.mounted) return;
                        if (!res.ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(res.messageOrNull ?? 'Error'),
                              backgroundColor: MelodixColors.elevated,
                            ),
                          );
                        }
                      },
                      onMore: () => showAddToPlaylistSheet(context, ref, track),
                    );
                  },
                ),
    );
  }

  void _playAt(
    WidgetRef ref,
    BuildContext context,
    List<FavoriteItem> favorites,
    int index,
  ) {
    final tracks = favorites.map((f) => f.toTrack()).toList();
    ref.read(playerQueueControllerProvider.notifier).playTracks(
          tracks,
          startIndex: index,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reproduciendo · ${tracks[index].title}'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: MelodixColors.elevated,
        duration: const Duration(milliseconds: 1200),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 120),
      ),
    );
  }
}
