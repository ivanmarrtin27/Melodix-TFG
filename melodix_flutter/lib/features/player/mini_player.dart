import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/playback_controller.dart';
import '../../core/audio/playback_state.dart';
import '../../theme/melodix_colors.dart';
import '../home/widgets/cover_art.dart';
import '../shell/now_playing_stub.dart';
import 'full_player_sheet.dart';
import 'player_queue_controller.dart';
import 'youtube_embed.dart';
import 'youtube_iframe_bridge.dart';

/// Persistent mini-player with visible YouTube IFrame (≥200×200 when expanded).
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  static const chromeHeight = 64.0;
  static const embedHeight = 200.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(nowPlayingStubProvider);
    final session = ref.watch(playbackControllerProvider);
    final queue = ref.watch(playerQueueControllerProvider);
    final fullOpen = ref.watch(playerUiOpenProvider);
    final hasTrack = current != null;
    final hasVideo = (current?.youtubeVideoId ?? '').isNotEmpty ||
        (session.media?.youtubeVideoId ?? '').isNotEmpty;
    final showEmbed = hasVideo && !fullOpen;
    final isPlaying = session.state == PlaybackState.playing ||
        session.state == PlaybackState.buffering;
    final isLoading = session.state == PlaybackState.loading;

    final title = hasTrack ? current.title : 'Sin reproducción';
    final subtitle = !hasTrack
        ? 'Elige una pista en Inicio'
        : isLoading
            ? 'Resolviendo en YouTube…'
            : (session.errorMessage ?? current.artist);

    return Material(
      color: MelodixColors.elevated,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showEmbed)
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: YoutubeEmbed(minSize: 200, borderRadius: 10),
            ),
          InkWell(
            onTap: hasTrack
                ? () => showFullPlayerSheet(context, ref)
                : null,
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              height: chromeHeight,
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
                          style: TextStyle(
                            color: session.errorMessage != null
                                ? MelodixColors.accentSoft
                                : MelodixColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: MelodixColors.accent,
                        ),
                      ),
                    ),
                  IconButton(
                    tooltip: 'Anterior',
                    onPressed: hasTrack && (queue.canGoPrevious || hasVideo)
                        ? () => ref
                            .read(playerQueueControllerProvider.notifier)
                            .skipPrevious()
                        : null,
                    icon: const Icon(Icons.skip_previous_rounded),
                    color: MelodixColors.text,
                  ),
                  IconButton(
                    tooltip: isPlaying ? 'Pausa' : 'Reproducir',
                    onPressed: hasTrack
                        ? () => ref
                            .read(playerQueueControllerProvider.notifier)
                            .togglePlayPause()
                        : null,
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    color: MelodixColors.text,
                  ),
                  IconButton(
                    tooltip: 'Siguiente',
                    onPressed: hasTrack && queue.canGoNext
                        ? () => ref
                            .read(playerQueueControllerProvider.notifier)
                            .skipNext()
                        : null,
                    icon: const Icon(Icons.skip_next_rounded),
                    color: MelodixColors.text,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
