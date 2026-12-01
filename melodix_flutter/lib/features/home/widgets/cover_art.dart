import 'package:material_ui/material_ui.dart';

import '../../../theme/melodix_colors.dart';

/// Compact network cover with decode size hint + branded fallback.
class CoverArt extends StatelessWidget {
  const CoverArt({
    super.key,
    required this.url,
    required this.size,
    this.borderRadius = 10,
    this.heroTag,
  });

  final String? url;
  final double size;
  final double borderRadius;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cachePx = (size * dpr).round().clamp(48, 512);
    final trimmed = url?.trim();
    final hasUrl = trimmed != null && trimmed.isNotEmpty;

    Widget child;
    if (hasUrl) {
      child = Image.network(
        trimmed,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: cachePx,
        cacheHeight: cachePx,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) => _Fallback(size: size),
        loadingBuilder: (context, image, progress) {
          if (progress == null) return image;
          return _Fallback(size: size, pulsing: true);
        },
      );
    } else {
      child = _Fallback(size: size);
    }

    final clipped = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: size, height: size, child: child),
    );

    if (heroTag == null) return clipped;
    return Hero(tag: heroTag!, child: clipped);
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.size, this.pulsing = false});

  final double size;
  final bool pulsing;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: MelodixColors.elevated,
      child: Center(
        child: Icon(
          Icons.music_note_rounded,
          color: pulsing ? MelodixColors.faint : MelodixColors.muted,
          size: size * 0.36,
        ),
      ),
    );
  }
}
