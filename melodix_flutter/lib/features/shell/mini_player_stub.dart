import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/playback_controller.dart';
import '../../core/audio/playback_state.dart';
import '../../theme/melodix_colors.dart';
import '../home/widgets/cover_art.dart';
import 'now_playing_stub.dart';

/// Persistent mini-player chrome. Selection from Home; real IFrame audio = F5.
class MiniPlayerStub extends ConsumerWidget {
  const MiniPlayerStub({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(nowPlayingStubProvider);
    final session = ref.watch(playbackControllerProvider);
    final hasTrack = current != null;
    final title = hasTrack ? current.title : 'Sin reproducción';
    final subtitle = hasTrack
        ? current.artist
        : 'El player IFrame llega en F5';
    final isPlaying = session.state == PlaybackState.playing;

    return Material(
      color: MelodixColors.elevated,
      child: InkWell(
        onTap: () {
          if (!hasTrack) return;
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Player completo (IFrame) en F5'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: MelodixColors.dock,
              duration: const Duration(milliseconds: 1400),
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 72),
            ),
          );
        },
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: MelodixColors.border),
            ),
          ),
          child: Row(
            children: [
              if (hasTrack)
                CoverArt(
                  url: current.coverUrl,
                  size: 44,
                  borderRadius: 8,
                )
              else
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: MelodixColors.dock,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: MelodixColors.border),
                  ),
                  child: const Icon(
                    Icons.music_note,
                    color: MelodixColors.muted,
                    size: 22,
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: MelodixColors.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: MelodixColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: hasTrack
                    ? () async {
                        final wasPlaying = isPlaying;
                        await ref
                            .read(playbackControllerProvider.notifier)
                            .togglePlayPause();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              wasPlaying
                                  ? 'Pausa (estado local) · audio IFrame en F5'
                                  : 'Play (estado local) · audio IFrame en F5',
                            ),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: MelodixColors.dock,
                            duration: const Duration(milliseconds: 1200),
                          ),
                        );
                      }
                    : null,
                icon: Icon(
                  isPlaying
                      ? Icons.pause_rounded
                      : (hasTrack
                          ? Icons.play_arrow_rounded
                          : Icons.play_arrow),
                ),
                color: MelodixColors.text,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
