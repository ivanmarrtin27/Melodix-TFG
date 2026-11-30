import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/melodix_colors.dart';
import 'auth_controller.dart';
import 'auth_status.dart';
import 'widgets/auth_action_button.dart';
import 'widgets/auth_atmosphere.dart';

enum _AuthAction { google, apple, guest }

/// Full-bleed Melodix auth: Google (+ Apple on iOS) + guest. No email/password.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _copyFade;
  late final Animation<Offset> _copySlide;
  late final List<Animation<double>> _buttonFades;
  late final List<Animation<Offset>> _buttonSlides;

  _AuthAction? _pending;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    );

    _logoFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.86, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.0, 0.48, curve: Curves.easeOutBack),
      ),
    );
    _copyFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.22, 0.58, curve: Curves.easeOut),
    );
    _copySlide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.22, 0.62, curve: Curves.easeOutCubic),
      ),
    );

    _buttonFades = List.generate(3, (i) {
      final start = 0.40 + (i * 0.11);
      final end = (start + 0.30).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _intro,
        curve: Interval(start, end, curve: Curves.easeOut),
      );
    });
    _buttonSlides = List.generate(3, (i) {
      final start = 0.40 + (i * 0.11);
      final end = (start + 0.32).clamp(0.0, 1.0);
      return Tween<Offset>(
        begin: const Offset(0, 0.18),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _intro,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _intro.value = 1;
      } else {
        _intro.forward();
      }
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  bool get _showApple =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> _run(_AuthAction action, Future<void> Function() fn) async {
    setState(() => _pending = action);
    try {
      await fn();
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider);
    final busy = session.busy ||
        session.status == AuthStatus.loading ||
        _pending != null;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: MelodixColors.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: MelodixColors.background,
        body: Stack(
          fit: StackFit.expand,
          children: [
            AuthAtmosphere(animate: !reduceMotion),
            SafeArea(
              child: Padding(
                padding:
                    EdgeInsets.fromLTRB(28, 20, 28, 16 + bottomInset * 0.2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(flex: 2),
                    FadeTransition(
                      opacity: _logoFade,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: Column(
                          children: [
                            Image.asset(
                              'assets/branding/melodix-logo.png',
                              width: 128,
                              height: 128,
                              fit: BoxFit.contain,
                              semanticLabel: 'Logo Melodix',
                            ),
                            const SizedBox(height: 22),
                            Text(
                              'Melodix',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    fontSize: 40,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                    height: 1.05,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeTransition(
                      opacity: _copyFade,
                      child: SlideTransition(
                        position: _copySlide,
                        child: Text(
                          'Música freemium con player oficial.\nEntra y empieza a escuchar.',
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: MelodixColors.muted,
                                    height: 1.5,
                                    fontSize: 15,
                                  ),
                        ),
                      ),
                    ),
                    const Spacer(flex: 3),
                    if (session.errorMessage != null) ...[
                      _ErrorBanner(
                        message: session.errorMessage!,
                        onDismiss: () => ref
                            .read(authControllerProvider.notifier)
                            .clearError(),
                      ),
                      const SizedBox(height: AuthActionButton.gap),
                    ],
                    ..._buildButtons(busy),
                    const SizedBox(height: 14),
                    FadeTransition(
                      opacity: _copyFade,
                      child: Text(
                        'Sin email ni contraseña en esta versión.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: MelodixColors.faint,
                              fontSize: 12,
                              letterSpacing: 0.1,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildButtons(bool busy) {
    final controller = ref.read(authControllerProvider.notifier);
    final widgets = <Widget>[];
    var index = 0;

    Widget wrap(Widget child) {
      final i = index.clamp(0, _buttonFades.length - 1);
      index++;
      return FadeTransition(
        opacity: _buttonFades[i],
        child: SlideTransition(
          position: _buttonSlides[i],
          child: Padding(
            padding: const EdgeInsets.only(bottom: AuthActionButton.gap),
            child: child,
          ),
        ),
      );
    }

    if (_showApple) {
      widgets.add(
        wrap(
          AuthActionButton(
            label: 'Continuar con Apple',
            variant: AuthButtonVariant.secondary,
            enabled: !busy,
            loading: _pending == _AuthAction.apple,
            icon: const Icon(Icons.apple, color: MelodixColors.text, size: 22),
            onPressed: () => _run(
              _AuthAction.apple,
              () => controller.signInWithApple(),
            ),
          ),
        ),
      );
    }

    widgets.add(
      wrap(
        AuthActionButton(
          label: 'Continuar con Google',
          variant: AuthButtonVariant.primary,
          enabled: !busy,
          loading: _pending == _AuthAction.google,
          icon: const _GoogleMark(),
          onPressed: () => _run(
            _AuthAction.google,
            () => controller.signInWithGoogle(),
          ),
        ),
      ),
    );

    widgets.add(
      wrap(
        AuthActionButton(
          label: 'Entrar sin iniciar sesión',
          variant: AuthButtonVariant.ghost,
          enabled: !busy,
          loading: _pending == _AuthAction.guest,
          onPressed: () => _run(
            _AuthAction.guest,
            () => controller.continueAsGuest(),
          ),
        ),
      ),
    );

    return widgets;
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MelodixColors.accentMuted,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
        child: Row(
          children: [
            const Icon(
              Icons.info_outline,
              color: MelodixColors.accentSoft,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: MelodixColors.text,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ),
            IconButton(
              onPressed: onDismiss,
              icon: const Icon(Icons.close, size: 18),
              color: MelodixColors.muted,
              tooltip: 'Cerrar',
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple G mark — avoids extra brand asset deps.
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: MelodixColors.text,
        fontWeight: FontWeight.w800,
        fontSize: 18,
        height: 1.1,
      ),
    );
  }
}
