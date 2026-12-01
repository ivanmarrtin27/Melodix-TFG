import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/melodix_colors.dart';
import '../../music/models/track.dart';
import '../library_controller.dart';
import '../library_result.dart';
import 'create_playlist_dialog.dart';

Future<void> showAddToPlaylistSheet(
  BuildContext context,
  WidgetRef ref,
  Track track,
) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: MelodixColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => _AddToPlaylistSheet(track: track),
  );
}

class _AddToPlaylistSheet extends ConsumerWidget {
  const _AddToPlaylistSheet({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryControllerProvider);
    final playlists = library.playlists;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: MelodixColors.faint,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Añadir a playlist',
              style: TextStyle(
                color: MelodixColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: MelodixColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.add, color: MelodixColors.accent),
              title: const Text(
                'Nueva playlist',
                style: TextStyle(color: MelodixColors.text),
              ),
              onTap: () async {
                final name = await showCreatePlaylistDialog(context);
                if (name == null || !context.mounted) return;
                final created = await ref
                    .read(libraryControllerProvider.notifier)
                    .createPlaylist(name);
                if (!context.mounted) return;
                if (!created.ok) {
                  _toast(context, created.messageOrNull ?? 'Error');
                  return;
                }
                final id = created.dataOrNull!.id;
                final add = await ref
                    .read(libraryControllerProvider.notifier)
                    .addTrackToPlaylist(id, track);
                if (!context.mounted) return;
                Navigator.of(context).pop();
                _toast(
                  context,
                  add is LibraryOk
                      ? 'Añadida a «$name»'
                      : (add.messageOrNull ?? 'Error'),
                );
              },
            ),
            if (playlists.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Aún no tienes playlists. Crea una arriba.',
                  style: TextStyle(color: MelodixColors.muted),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: playlists.length,
                  itemBuilder: (context, i) {
                    final p = playlists[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.queue_music_rounded,
                        color: MelodixColors.muted,
                      ),
                      title: Text(
                        p.name,
                        style: const TextStyle(color: MelodixColors.text),
                      ),
                      subtitle: Text(
                        '${p.trackCount} pista${p.trackCount == 1 ? '' : 's'}',
                        style: const TextStyle(
                          color: MelodixColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      onTap: () async {
                        final add = await ref
                            .read(libraryControllerProvider.notifier)
                            .addTrackToPlaylist(p.id, track);
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                        _toast(
                          context,
                          add is LibraryOk
                              ? 'Añadida a «${p.name}»'
                              : (add.messageOrNull ?? 'Error'),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _toast(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: MelodixColors.elevated,
        duration: const Duration(milliseconds: 1600),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 120),
      ),
    );
  }
}
