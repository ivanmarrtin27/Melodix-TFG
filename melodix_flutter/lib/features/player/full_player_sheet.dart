import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/playback_controller.dart';
import '../../core/audio/playback_state.dart';
import '../../theme/melodix_colors.dart';
import '../home/widgets/cover_art.dart';
import '../library/library_controller.dart';
import '../library/widgets/add_to_playlist_sheet.dart';
import '../music/models/track.dart';
import '../shell/now_playing_stub.dart';
import 'player_queue_controller.dart';
import 'youtube_embed.dart';
import 'youtube_iframe_bridge.dart';

Future<void> showFullPlayerSheet(BuildContext context, WidgetRef ref) async {
  ref.read(playerUiOpenProvider.notifier).open();
  try {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      enableDrag: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      barrierColor: MelodixColors.overlay,
      builder: (context) => const FullPlayerSheet(),
    );
  } finally {
    ref.read(playerUiOpenProvider.notifier).close();
  }
}

/// Full player — Apple Music–like layout (Melodix-Web / screenshot).
class FullPlayerSheet extends ConsumerWidget {
  const FullPlayerSheet({super.key});

  static const _artRadius = 22.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(nowPlayingStubProvider);
    final session = ref.watch(playbackControllerProvider);
    final queue = ref.watch(playerQueueControllerProvider);
    final visual = ref.watch(playerVisualModeProvider);
    final shuffleOn = ref.watch(playerShuffleProvider);
    final mediaQuery = MediaQuery.of(context);
    final topInset = mediaQuery.padding.top;
    final bottomInset = mediaQuery.padding.bottom;

    final library = ref.watch(libraryControllerProvider);
    final title = current?.title ?? 'Sin pista';
    final artist = current?.artist ?? '';
    final coverUrl = current?.coverUrl;
    final videoId = current?.youtubeVideoId ??
        session.media?.youtubeVideoId ??
        '';
    final isLiked = videoId.isNotEmpty && library.isLiked(videoId);
    final isPlaying = session.state == PlaybackState.playing ||
        session.state == PlaybackState.buffering;
    final hasVideo = videoId.isNotEmpty;
    final showVideo = visual == PlayerVisualMode.video && hasVideo;

    // Edge-to-edge fullscreen sheet (full viewport, ambient under status bar).
    return SizedBox(
      height: mediaQuery.size.height,
      width: mediaQuery.size.width,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _AmbientBackdrop(coverUrl: coverUrl),
          Column(
            children: [
              SizedBox(height: topInset + 8),
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: _CoverVideoSlot(
                            coverUrl: coverUrl,
                            showVideo: showVideo,
                            hasVideo: hasVideo,
                            borderRadius: _artRadius,
                            onToggleVisual: hasVideo
                                ? () => ref
                                    .read(
                                      playerVisualModeProvider.notifier,
                                    )
                                    .toggle()
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _TitleRow(
                        title: title,
                        artist: artist,
                        isLiked: isLiked,
                        hasActions: current != null && videoId.isNotEmpty,
                        onFavorite: () => _toggleFavorite(
                          context,
                          ref,
                          current!,
                          videoId,
                        ),
                        onMore: () => _showMoreMenu(
                          context,
                          ref,
                          current!,
                          videoId,
                          showVideo: showVideo,
                          hasVideo: hasVideo,
                        ),
                      ),
                      if (session.errorMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          session.errorMessage!,
                          style: const TextStyle(
                            color: MelodixColors.accentSoft,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      _ProgressSection(
                        position: session.position,
                        duration: session.duration,
                        isPlaying: isPlaying,
                        onSeek: (d) => ref
                            .read(youtubeIframeBridgeProvider.notifier)
                            .seekTo(d),
                      ),
                      const SizedBox(height: 8),
                      _TransportRow(
                        isPlaying: isPlaying,
                        canPlay: current != null,
                        canNext: shuffleOn
                            ? queue.tracks.length > 1
                            : queue.canGoNext,
                        onPrevious: () => ref
                            .read(playerQueueControllerProvider.notifier)
                            .skipPrevious(),
                        onPlayPause: () => ref
                            .read(playerQueueControllerProvider.notifier)
                            .togglePlayPause(),
                        onNext: () => ref
                            .read(playerQueueControllerProvider.notifier)
                            .skipNext(),
                      ),
                      const SizedBox(height: 4),
                      _BottomActionsRow(
                        shuffleOn: shuffleOn,
                        onLyrics: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Letras próximamente',
                              ),
                              backgroundColor: MelodixColors.elevated,
                            ),
                          );
                        },
                        onQueue: () => _showQueueSheet(context, ref),
                        onShuffle: () => ref
                            .read(playerShuffleProvider.notifier)
                            .toggle(),
                      ),
                      SizedBox(height: 8 + bottomInset),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _toggleFavorite(
    BuildContext context,
    WidgetRef ref,
    NowPlayingStub current,
    String videoId,
  ) async {
    final track = Track(
      videoId: videoId,
      title: current.title,
      artist: current.artist,
      thumbnailUrl: current.coverUrl,
    );
    final res =
        await ref.read(libraryControllerProvider.notifier).toggleFavorite(track);
    if (!context.mounted) return;
    if (!res.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.messageOrNull ?? 'Error'),
          backgroundColor: MelodixColors.elevated,
        ),
      );
    }
  }

  void _showMoreMenu(
    BuildContext context,
    WidgetRef ref,
    NowPlayingStub current,
    String videoId, {
    required bool showVideo,
    required bool hasVideo,
  }) {
    final track = Track(
      videoId: videoId,
      title: current.title,
      artist: current.artist,
      thumbnailUrl: current.coverUrl,
    );
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: MelodixColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: MelodixColors.faint,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              ListTile(
                leading: Icon(
                  showVideo
                      ? Icons.album_outlined
                      : Icons.smart_display_outlined,
                  color: MelodixColors.text,
                ),
                title: Text(
                  showVideo ? 'Ver portada' : 'Ver vídeo',
                  style: const TextStyle(color: MelodixColors.text),
                ),
                enabled: hasVideo,
                onTap: !hasVideo
                    ? null
                    : () {
                        Navigator.pop(ctx);
                        ref
                            .read(playerVisualModeProvider.notifier)
                            .setMode(
                              showVideo
                                  ? PlayerVisualMode.cover
                                  : PlayerVisualMode.video,
                            );
                      },
              ),
              ListTile(
                leading: const Icon(
                  Icons.playlist_add_rounded,
                  color: MelodixColors.text,
                ),
                title: const Text(
                  'Añadir a playlist',
                  style: TextStyle(color: MelodixColors.text),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  showAddToPlaylistSheet(context, ref, track);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _showQueueSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: MelodixColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => const _QueueSheet(),
    );
  }
}

/// Blurred / dimmed album-art full-bleed background.
class _AmbientBackdrop extends StatelessWidget {
  const _AmbientBackdrop({required this.coverUrl});

  final String? coverUrl;

  @override
  Widget build(BuildContext context) {
    final url = coverUrl?.trim();
    final hasUrl = url != null && url.isNotEmpty;

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFF0C0C0C)),
        if (hasUrl)
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
            child: Image.network(
              url,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.shrink(),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.35),
                Colors.black.withValues(alpha: 0.72),
                const Color(0xFF0A0A0A),
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

/// Cover ↔ video swap in the same rounded square slot (≥200).
class _CoverVideoSlot extends StatelessWidget {
  const _CoverVideoSlot({
    required this.coverUrl,
    required this.showVideo,
    required this.hasVideo,
    required this.borderRadius,
    required this.onToggleVisual,
  });

  final String? coverUrl;
  final bool showVideo;
  final bool hasVideo;
  final double borderRadius;
  final VoidCallback? onToggleVisual;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = (constraints.biggest.shortestSide).clamp(200.0, 420.0);
        return SizedBox(
          width: side,
          height: side,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.55),
                  blurRadius: 36,
                  spreadRadius: 2,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Keep IFrame mounted whenever there is a video so playback
                  // continues; visible & ≥200 when showVideo (ToS).
                  if (hasVideo)
                    YoutubeEmbed(
                      minSize: 200,
                      aspectRatio: 1,
                      borderRadius: 0,
                      expand: true,
                    ),
                  if (!showVideo)
                    GestureDetector(
                      onTap: onToggleVisual,
                      child: CoverArt(
                        url: coverUrl,
                        size: side,
                        borderRadius: 0,
                      ),
                    ),
                  if (showVideo && onToggleVisual != null)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: _CircleIconButton(
                        tooltip: 'Ver portada',
                        icon: Icons.album_outlined,
                        onPressed: onToggleVisual!,
                        size: 34,
                        iconSize: 18,
                      ),
                    ),
                  if (!showVideo && hasVideo)
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: _CircleIconButton(
                        tooltip: 'Ver vídeo',
                        icon: Icons.smart_display_outlined,
                        onPressed: onToggleVisual!,
                        size: 34,
                        iconSize: 18,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({
    required this.title,
    required this.artist,
    required this.isLiked,
    required this.hasActions,
    required this.onFavorite,
    required this.onMore,
  });

  final String title;
  final String artist;
  final bool isLiked;
  final bool hasActions;
  final VoidCallback onFavorite;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: MelodixColors.text,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: MelodixColors.muted,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        if (hasActions) ...[
          const SizedBox(width: 10),
          _CircleIconButton(
            tooltip: isLiked ? 'Quitar de Me gusta' : 'Me gusta',
            icon: isLiked ? Icons.favorite : Icons.favorite_border,
            color: isLiked ? MelodixColors.accent : MelodixColors.text,
            onPressed: onFavorite,
            size: 34,
            iconSize: 16,
          ),
          const SizedBox(width: 8),
          _CircleIconButton(
            tooltip: 'Más',
            icon: Icons.more_horiz_rounded,
            onPressed: onMore,
            size: 34,
            iconSize: 18,
          ),
        ],
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = 34,
    this.iconSize = 16,
    this.color = MelodixColors.text,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final double size;
  final double iconSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.12),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: iconSize, color: color),
          ),
        ),
      ),
    );
  }
}

class _ProgressSection extends StatelessWidget {
  const _ProgressSection({
    required this.position,
    required this.duration,
    required this.isPlaying,
    required this.onSeek,
  });

  final Duration position;
  final Duration duration;
  final bool isPlaying;
  final ValueChanged<Duration> onSeek;

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final h = d.inHours;
    if (h > 0) return '$h:$m:$s';
    return '${d.inMinutes}:$s';
  }

  @override
  Widget build(BuildContext context) {
    final total = duration.inMilliseconds;
    final value = total <= 0
        ? 0.0
        : (position.inMilliseconds / total).clamp(0.0, 1.0);
    final remaining = total <= 0
        ? Duration.zero
        : Duration(milliseconds: (total - position.inMilliseconds).clamp(0, total));

    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: MelodixColors.text,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.22),
            thumbColor: MelodixColors.text,
            overlayColor: Colors.white.withValues(alpha: 0.12),
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          ),
          child: Slider(
            value: value,
            onChanged: total <= 0
                ? null
                : (v) => onSeek(
                      Duration(milliseconds: (v * total).round()),
                    ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(
                  _fmt(position),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 12,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Expanded(
                child: _PlayingStatus(isPlaying: isPlaying),
              ),
              SizedBox(
                width: 52,
                child: Text(
                  total <= 0 ? '-0:00' : '-${_fmt(remaining)}',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 12,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlayingStatus extends StatelessWidget {
  const _PlayingStatus({required this.isPlaying});

  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    final label = isPlaying ? 'REPRODUCIENDO' : 'PAUSADO';
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _MiniBars(active: isPlaying),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _MiniBars extends StatefulWidget {
  const _MiniBars({required this.active});

  final bool active;

  @override
  State<_MiniBars> createState() => _MiniBarsState();
}

class _MiniBarsState extends State<_MiniBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.active) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(covariant _MiniBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.active && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.value = 0.2;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const heights = [0.45, 1.0, 0.65, 0.85, 0.4];
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return SizedBox(
          width: 14,
          height: 12,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(5, (i) {
              final phase = (_ctrl.value + i * 0.18) % 1.0;
              final wave = widget.active
                  ? (0.35 + 0.65 * (1 - (phase - 0.5).abs() * 2))
                  : 0.28;
              final h = 12 * heights[i] * wave;
              return Container(
                width: 1.8,
                height: h.clamp(2.0, 12.0),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(
                    alpha: widget.active ? 0.75 : 0.35,
                  ),
                  borderRadius: BorderRadius.circular(1),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _TransportRow extends StatelessWidget {
  const _TransportRow({
    required this.isPlaying,
    required this.canPlay,
    required this.canNext,
    required this.onPrevious,
    required this.onPlayPause,
    required this.onNext,
  });

  final bool isPlaying;
  final bool canPlay;
  final bool canNext;
  final VoidCallback onPrevious;
  final VoidCallback onPlayPause;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          iconSize: 38,
          onPressed: canPlay ? onPrevious : null,
          icon: const Icon(Icons.skip_previous_rounded),
          color: MelodixColors.text,
          disabledColor: MelodixColors.faint,
        ),
        const SizedBox(width: 18),
        IconButton(
          iconSize: 52,
          onPressed: canPlay ? onPlayPause : null,
          icon: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
          color: MelodixColors.text,
          disabledColor: MelodixColors.faint,
        ),
        const SizedBox(width: 18),
        IconButton(
          iconSize: 38,
          onPressed: canNext ? onNext : null,
          icon: const Icon(Icons.skip_next_rounded),
          color: MelodixColors.text,
          disabledColor: MelodixColors.faint,
        ),
      ],
    );
  }
}

class _BottomActionsRow extends StatelessWidget {
  const _BottomActionsRow({
    required this.shuffleOn,
    required this.onLyrics,
    required this.onQueue,
    required this.onShuffle,
  });

  final bool shuffleOn;
  final VoidCallback onLyrics;
  final VoidCallback onQueue;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'Letras',
            onPressed: onLyrics,
            icon: Icon(
              Icons.chat_bubble_outline_rounded,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          IconButton(
            tooltip: 'Cola',
            onPressed: onQueue,
            icon: Icon(
              Icons.queue_music_rounded,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          IconButton(
            tooltip: shuffleOn ? 'Aleatorio activado' : 'Aleatorio',
            onPressed: onShuffle,
            icon: Icon(
              Icons.shuffle_rounded,
              color: shuffleOn
                  ? MelodixColors.accentSoft
                  : Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

class _QueueSheet extends ConsumerWidget {
  const _QueueSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(playerQueueControllerProvider);
    final maxH = MediaQuery.of(context).size.height * 0.55;

    return SafeArea(
      child: SizedBox(
        height: maxH,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: MelodixColors.faint,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Cola',
                  style: TextStyle(
                    color: MelodixColors.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Expanded(
              child: queue.isEmpty
                  ? const Center(
                      child: Text(
                        'La cola está vacía',
                        style: TextStyle(color: MelodixColors.muted),
                      ),
                    )
                  : ListView.builder(
                      itemCount: queue.tracks.length,
                      itemBuilder: (context, i) {
                        final track = queue.tracks[i];
                        final active = i == queue.currentIndex;
                        return ListTile(
                          selected: active,
                          selectedTileColor: Colors.white.withValues(alpha: 0.08),
                          leading: CoverArt(
                            url: track.thumbnailUrl,
                            size: 44,
                            borderRadius: 8,
                          ),
                          title: Text(
                            track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: MelodixColors.text,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            track.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: MelodixColors.muted),
                          ),
                          onTap: () {
                            ref
                                .read(playerQueueControllerProvider.notifier)
                                .playAt(i);
                            Navigator.pop(context);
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
}
