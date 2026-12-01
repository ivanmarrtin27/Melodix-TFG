import 'package:material_ui/material_ui.dart';

import '../../../theme/melodix_colors.dart';

/// Dark gradient + soft brand-red washes. Optional ambient pulse (respects
/// reduced motion via [animate]).
class AuthAtmosphere extends StatefulWidget {
  const AuthAtmosphere({super.key, this.animate = true});

  final bool animate;

  @override
  State<AuthAtmosphere> createState() => _AuthAtmosphereState();
}

class _AuthAtmosphereState extends State<AuthAtmosphere>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    );
    if (widget.animate) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant AuthAtmosphere oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate == oldWidget.animate) return;
    if (widget.animate) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse
        ..stop()
        ..value = 0.5;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final t = widget.animate ? _pulse.value : 0.5;
        final topAlpha = 0.18 + (t * 0.08);
        final bottomAlpha = 0.08 + ((1 - t) * 0.05);

        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF16090C),
                MelodixColors.background,
                Color(0xFF070707),
              ],
              stops: [0.0, 0.42, 1.0],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: -100,
                right: -70,
                child: _GlowOrb(
                  size: 280,
                  color: MelodixColors.accent.withValues(alpha: topAlpha),
                ),
              ),
              Positioned(
                top: 180,
                left: -120,
                child: _GlowOrb(
                  size: 260,
                  color: MelodixColors.accentSoft.withValues(alpha: bottomAlpha),
                ),
              ),
              Positioned(
                bottom: 40,
                right: -40,
                child: _GlowOrb(
                  size: 200,
                  color: MelodixColors.accent.withValues(alpha: 0.06 + t * 0.03),
                ),
              ),
              // Soft vignette so CTAs sit on a calmer plane.
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x00000000),
                        Color(0x66000000),
                      ],
                      stops: [0.55, 1.0],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
