import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/melodix_colors.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_status.dart';
import '../player/mini_player.dart';
import '../player/youtube_iframe_bridge.dart';
import '../shell/now_playing_stub.dart';
import 'library_controller.dart';
import 'library_result.dart';
import 'library_state.dart';
import 'widgets/create_playlist_dialog.dart';

/// F7 Biblioteca — favoritos + playlists (cloud RLS o local invitado).
class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryControllerProvider);
    final auth = ref.watch(authControllerProvider);
    final nowPlaying = ref.watch(nowPlayingStubProvider);
    final hasVideo = (nowPlaying?.youtubeVideoId ?? '').isNotEmpty;
    final fullOpen = ref.watch(playerUiOpenProvider);
    final bottomClearance = hasVideo && !fullOpen
        ? MiniPlayer.chromeHeight + MiniPlayer.embedHeight + 24
        : MiniPlayer.chromeHeight + 24;

    return Scaffold(
      key: const ValueKey('library_screen'),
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
          child: RefreshIndicator(
            color: MelodixColors.accent,
            backgroundColor: MelodixColors.elevated,
            onRefresh: () =>
                ref.read(libraryControllerProvider.notifier).refreshAll(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Biblioteca',
                            style: TextStyle(
                              color: MelodixColors.text,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Nueva playlist',
                          onPressed: () => _createPlaylist(context, ref),
                          icon: const Icon(
                            Icons.add_rounded,
                            color: MelodixColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Text(
                      _subtitle(auth, library),
                      style: const TextStyle(
                        color: MelodixColors.muted,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                if (library.errorMessage != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: Text(
                        library.errorMessage!,
                        style: const TextStyle(
                          color: MelodixColors.accentSoft,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: _FavoritesTile(
                    count: library.favorites.length,
                    onTap: () => context.go('/library/favorites'),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                    child: Text(
                      'Playlists',
                      style: TextStyle(
                        color: MelodixColors.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (!library.playlistsLoaded)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: MelodixColors.accent,
                        ),
                      ),
                    ),
                  )
                else if (library.playlists.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Aún no tienes playlists.',
                            style: TextStyle(color: MelodixColors.muted),
                          ),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            onPressed: () => _createPlaylist(context, ref),
                            icon: const Icon(Icons.add),
                            label: const Text('Crear playlist'),
                            style: TextButton.styleFrom(
                              foregroundColor: MelodixColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final p = library.playlists[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 4,
                          ),
                          leading: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: MelodixColors.elevated,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: MelodixColors.border),
                            ),
                            child: const Icon(
                              Icons.queue_music_rounded,
                              color: MelodixColors.muted,
                            ),
                          ),
                          title: Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: MelodixColors.text,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${p.trackCount} pista${p.trackCount == 1 ? '' : 's'}',
                            style: const TextStyle(
                              color: MelodixColors.muted,
                              fontSize: 12,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: MelodixColors.muted,
                          ),
                          onTap: () => context.go('/library/playlist/${p.id}'),
                          onLongPress: () =>
                              _playlistMenu(context, ref, p.id, p.name),
                        );
                      },
                      childCount: library.playlists.length,
                    ),
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(height: bottomClearance),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _subtitle(AuthSession auth, LibraryState library) {
    if (library.backend == LibraryBackendKind.cloud) {
      return 'Sincronizado con tu cuenta';
    }
    if (auth.status == AuthStatus.guest) {
      return 'Modo invitado · guardado en este dispositivo '
          '(se podrá fusionar al iniciar sesión)';
    }
    return 'Biblioteca local';
  }

  Future<void> _createPlaylist(BuildContext context, WidgetRef ref) async {
    final name = await showCreatePlaylistDialog(context);
    if (name == null || !context.mounted) return;
    final res =
        await ref.read(libraryControllerProvider.notifier).createPlaylist(name);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          res is LibraryOk
              ? 'Playlist «$name» creada'
              : (res.messageOrNull ?? 'No se pudo crear'),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: MelodixColors.elevated,
      ),
    );
  }

  Future<void> _playlistMenu(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: MelodixColors.surface,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: MelodixColors.text),
              title: const Text(
                'Renombrar',
                style: TextStyle(color: MelodixColors.text),
              ),
              onTap: () => Navigator.pop(ctx, 'rename'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: MelodixColors.accent),
              title: const Text(
                'Eliminar',
                style: TextStyle(color: MelodixColors.accent),
              ),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    if (action == 'rename') {
      final next = await showCreatePlaylistDialog(
        context,
        title: 'Renombrar playlist',
        initialName: name,
        confirmLabel: 'Guardar',
      );
      if (next == null || !context.mounted) return;
      await ref.read(libraryControllerProvider.notifier).renamePlaylist(id, next);
    } else if (action == 'delete') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: MelodixColors.elevated,
          title: const Text(
            'Eliminar playlist',
            style: TextStyle(color: MelodixColors.text),
          ),
          content: Text(
            '¿Eliminar «$name»? Esta acción no se puede deshacer.',
            style: const TextStyle(color: MelodixColors.muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: MelodixColors.accent,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Eliminar'),
            ),
          ],
        ),
      );
      if (ok == true && context.mounted) {
        await ref.read(libraryControllerProvider.notifier).deletePlaylist(id);
      }
    }
  }
}

class _FavoritesTile extends StatelessWidget {
  const _FavoritesTile({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: MelodixColors.elevated,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [MelodixColors.accent, Color(0xFF7A1020)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.favorite,
                    color: MelodixColors.text,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Me gusta',
                        style: TextStyle(
                          color: MelodixColors.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$count canción${count == 1 ? '' : 'es'}',
                        style: const TextStyle(
                          color: MelodixColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: MelodixColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
