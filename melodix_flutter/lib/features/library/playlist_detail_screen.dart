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
import 'library_result.dart';
import 'widgets/create_playlist_dialog.dart';
import 'widgets/library_track_row.dart';

final playlistTracksProvider =
    FutureProvider.autoDispose.family<List<PlaylistTrackItem>, String>(
  (ref, playlistId) async {
    final res = await ref
        .read(libraryControllerProvider.notifier)
        .loadPlaylistTracks(playlistId);
    if (!res.ok) {
      throw Exception(res.messageOrNull ?? 'No se pudieron cargar las pistas.');
    }
    return res.dataOrNull ?? const [];
  },
);

class PlaylistDetailScreen extends ConsumerWidget {
  const PlaylistDetailScreen({super.key, required this.playlistId});

  final String playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryControllerProvider);
    final summary = library.playlists.where((p) => p.id == playlistId);
    final name = summary.isEmpty ? 'Playlist' : summary.first.name;
    final tracksAsync = ref.watch(playlistTracksProvider(playlistId));
    final nowPlaying = ref.watch(nowPlayingStubProvider);
    final hasVideo = (nowPlaying?.youtubeVideoId ?? '').isNotEmpty;
    final fullOpen = ref.watch(playerUiOpenProvider);
    final bottomClearance = hasVideo && !fullOpen
        ? MiniPlayer.chromeHeight + MiniPlayer.embedHeight + 24
        : MiniPlayer.chromeHeight + 24;

    return Scaffold(
      key: ValueKey('playlist_detail_$playlistId'),
      backgroundColor: MelodixColors.background,
      appBar: AppBar(
        backgroundColor: MelodixColors.background,
        foregroundColor: MelodixColors.text,
        title: Text(name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/library'),
        ),
        actions: [
          IconButton(
            tooltip: 'Renombrar',
            onPressed: () async {
              final next = await showCreatePlaylistDialog(
                context,
                title: 'Renombrar playlist',
                initialName: name,
                confirmLabel: 'Guardar',
              );
              if (next == null || !context.mounted) return;
              await ref
                  .read(libraryControllerProvider.notifier)
                  .renamePlaylist(playlistId, next);
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Eliminar',
            onPressed: () => _confirmDelete(context, ref, name),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: tracksAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: MelodixColors.accent),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              e.toString().replaceFirst('Exception: ', ''),
              style: const TextStyle(color: MelodixColors.accentSoft),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.fromLTRB(32, 0, 32, bottomClearance),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.queue_music_outlined,
                      size: 48,
                      color: MelodixColors.muted,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Playlist vacía',
                      style: TextStyle(
                        color: MelodixColors.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Añade pistas desde Buscar o el reproductor.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: MelodixColors.muted),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.only(bottom: bottomClearance),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final track = item.toTrack();
              final liked = library.isLiked(track.videoId);
              return LibraryTrackRow(
                track: track,
                isFavorite: liked,
                onTap: () {
                  final tracks = items.map((e) => e.toTrack()).toList();
                  ref.read(playerQueueControllerProvider.notifier).playTracks(
                        tracks,
                        startIndex: index,
                      );
                },
                onFavorite: () async {
                  await ref
                      .read(libraryControllerProvider.notifier)
                      .toggleFavorite(track);
                },
                onMore: () async {
                  final action = await showModalBottomSheet<String>(
                    context: context,
                    backgroundColor: MelodixColors.surface,
                    builder: (ctx) => SafeArea(
                      child: ListTile(
                        leading: const Icon(
                          Icons.remove_circle_outline,
                          color: MelodixColors.accent,
                        ),
                        title: const Text(
                          'Quitar de la playlist',
                          style: TextStyle(color: MelodixColors.text),
                        ),
                        onTap: () => Navigator.pop(ctx, 'remove'),
                      ),
                    ),
                  );
                  if (action != 'remove' || !context.mounted) return;
                  final res = await ref
                      .read(libraryControllerProvider.notifier)
                      .removeTrackFromPlaylist(
                        playlistId: playlistId,
                        trackRowId: item.id,
                      );
                  if (!context.mounted) return;
                  if (res is LibraryOk) {
                    ref.invalidate(playlistTracksProvider(playlistId));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(res.messageOrNull ?? 'Error'),
                        backgroundColor: MelodixColors.elevated,
                      ),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String name,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MelodixColors.elevated,
        title: const Text(
          'Eliminar playlist',
          style: TextStyle(color: MelodixColors.text),
        ),
        content: Text(
          '¿Eliminar «$name»?',
          style: const TextStyle(color: MelodixColors.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: MelodixColors.accent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await ref.read(libraryControllerProvider.notifier).deletePlaylist(playlistId);
    if (context.mounted) context.go('/library');
  }
}
