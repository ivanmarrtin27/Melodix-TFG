import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:youtube_player/youtube_player.dart';

import '../../theme/melodix_colors.dart';
import 'youtube_iframe_bridge.dart';

/// Official YouTube IFrame surface. Minimum viewport 200×200 (embed policy).
class YoutubeEmbed extends ConsumerWidget {
  const YoutubeEmbed({
    super.key,
    this.minSize = 200,
    this.aspectRatio = 16 / 9,
    this.borderRadius = 12,
    this.expand = false,
  });

  /// Policy floor for visible player.
  final double minSize;
  final double aspectRatio;
  final double borderRadius;

  /// When true, fill the parent constraints (used for cover-sized square slot).
  final bool expand;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(youtubeIframeBridgeProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : minSize;
        final maxH = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : double.infinity;

        double width;
        double height;

        if (expand && maxH.isFinite) {
          // Fill the given box; letterbox inside if aspect differs.
          width = maxW < minSize ? minSize : maxW;
          height = maxH < minSize ? minSize : maxH;
          if (width < minSize) width = minSize;
          if (height < minSize) height = minSize;
        } else {
          width = maxW;
          height = width / aspectRatio;
          if (height < minSize) {
            height = minSize;
            width = height * aspectRatio;
          }
          if (width < minSize) {
            width = minSize;
            height = width / aspectRatio;
            if (height < minSize) height = minSize;
          }
          if (maxH.isFinite && height > maxH) {
            height = maxH < minSize ? minSize : maxH;
            width = height * aspectRatio;
            if (width < minSize) {
              width = minSize;
              height = width / aspectRatio;
            }
          }
        }

        return Align(
          alignment: Alignment.center,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: ColoredBox(
              color: MelodixColors.dock,
              child: SizedBox(
                width: width,
                height: height,
                child: controller == null
                    ? const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: MelodixColors.accent,
                        ),
                      )
                    : YoutubePlayer(
                        controller: controller,
                        aspectRatio: width / height,
                        backgroundColor: MelodixColors.dock,
                        // Keep session across brief rebuilds in shell.
                        keepAlive: true,
                        // Start as soon as mounted (mini may be < half viewport).
                        // Web may still block unmuted autoplay after async resolve;
                        // the video loads — user taps ▶ (see YoutubeIframeBridge).
                        autoPlayWhenVisible: false,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
