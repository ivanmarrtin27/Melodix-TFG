import 'package:material_ui/material_ui.dart';

import '../../../theme/melodix_colors.dart';

enum AuthButtonVariant { primary, secondary, ghost }

/// Homogeneous auth CTAs (same height / radius / spacing / press feedback).
class AuthActionButton extends StatefulWidget {
  const AuthActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AuthButtonVariant.secondary,
    this.enabled = true,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final AuthButtonVariant variant;
  final bool enabled;
  final bool loading;

  static const double height = 54;
  static const double radius = 14;
  static const double gap = 12;

  @override
  State<AuthActionButton> createState() => _AuthActionButtonState();
}

class _AuthActionButtonState extends State<AuthActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final interactive =
        widget.enabled && !widget.loading && widget.onPressed != null;
    final colors = _colorsFor(widget.variant);

    return AnimatedScale(
      scale: !reduceMotion && _pressed && interactive ? 0.97 : 1,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: widget.enabled || widget.loading ? 1 : 0.55,
        duration: const Duration(milliseconds: 160),
        child: Material(
          color: colors.background,
          elevation: widget.variant == AuthButtonVariant.primary ? 1.5 : 0,
          shadowColor: MelodixColors.accent.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(AuthActionButton.radius),
          child: InkWell(
            onTap: interactive ? widget.onPressed : null,
            onTapDown:
                interactive ? (_) => setState(() => _pressed = true) : null,
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            borderRadius: BorderRadius.circular(AuthActionButton.radius),
            splashColor: MelodixColors.accent.withValues(alpha: 0.12),
            highlightColor: MelodixColors.accent.withValues(alpha: 0.06),
            child: Container(
              height: AuthActionButton.height,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AuthActionButton.radius),
                border: colors.border == null
                    ? null
                    : Border.all(color: colors.border!, width: 1),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: widget.loading
                    ? Center(
                        key: const ValueKey('loading'),
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.3,
                            color: colors.foreground,
                          ),
                        ),
                      )
                    : Row(
                        key: const ValueKey('label'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (widget.icon != null) ...[
                            SizedBox(
                              width: 22,
                              height: 22,
                              child: Center(child: widget.icon),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Flexible(
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.foreground,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.15,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  _ButtonColors _colorsFor(AuthButtonVariant variant) {
    switch (variant) {
      case AuthButtonVariant.primary:
        return const _ButtonColors(
          background: MelodixColors.accent,
          foreground: MelodixColors.text,
        );
      case AuthButtonVariant.secondary:
        return const _ButtonColors(
          background: MelodixColors.elevated,
          foreground: MelodixColors.text,
          border: MelodixColors.border,
        );
      case AuthButtonVariant.ghost:
        return const _ButtonColors(
          background: Colors.transparent,
          foreground: MelodixColors.muted,
          border: MelodixColors.border,
        );
    }
  }
}

class _ButtonColors {
  const _ButtonColors({
    required this.background,
    required this.foreground,
    this.border,
  });

  final Color background;
  final Color foreground;
  final Color? border;
}
