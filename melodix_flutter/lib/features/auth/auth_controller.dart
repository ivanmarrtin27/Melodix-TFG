import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase_bootstrap.dart';
import 'apple_auth_service.dart';
import 'auth_status.dart';
import 'google_auth_service.dart';
import 'guest_store.dart';

final guestStoreProvider = Provider<GuestStore>((ref) => GuestStore());

final googleAuthServiceProvider =
    Provider<GoogleAuthService>((ref) => GoogleAuthService());

final appleAuthServiceProvider =
    Provider<AppleAuthService>((ref) => AppleAuthService());

final authControllerProvider =
    NotifierProvider<AuthController, AuthSession>(AuthController.new);

class AuthController extends Notifier<AuthSession> {
  StreamSubscription<AuthState>? _authSub;

  GuestStore get _guest => ref.read(guestStoreProvider);
  GoogleAuthService get _google => ref.read(googleAuthServiceProvider);
  AppleAuthService get _apple => ref.read(appleAuthServiceProvider);

  @override
  AuthSession build() {
    ref.onDispose(() {
      _authSub?.cancel();
      _authSub = null;
    });

    // Kick async bootstrap without blocking build.
    Future.microtask(_bootstrap);
    return AuthSession.loading;
  }

  Future<void> _bootstrap() async {
    try {
      if (!melodixSupabaseReady) {
        final guest = await _guest.isGuest();
        if (!ref.mounted) return;
        state = guest ? AuthSession.guest : AuthSession.signedOut;
        return;
      }

      _authSub?.cancel();
      _authSub = Supabase.instance.client.auth.onAuthStateChange.listen(
        (data) async {
          await _applySupabaseSession(data.session);
        },
      );

      final session = Supabase.instance.client.auth.currentSession;
      await _applySupabaseSession(session);
    } catch (e) {
      if (!ref.mounted) return;
      state = AuthSession.signedOut.copyWith(
        errorMessage: 'No se pudo restaurar la sesión.',
      );
      debugPrint('Auth bootstrap error: $e');
    }
  }

  Future<void> _applySupabaseSession(Session? session) async {
    if (!ref.mounted) return;
    if (session != null) {
      await _guest.clear();
      if (!ref.mounted) return;
      state = AuthSession(
        status: AuthStatus.authenticated,
        user: session.user,
      );
      return;
    }

    final guest = await _guest.isGuest();
    if (!ref.mounted) return;
    state = guest ? AuthSession.guest : AuthSession.signedOut;
  }

  Future<void> continueAsGuest() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await _guest.setGuest(true);
      if (!ref.mounted) return;
      state = AuthSession.guest;
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        busy: false,
        errorMessage: 'No se pudo activar el modo invitado.',
      );
    }
  }

  Future<void> signInWithGoogle() async {
    if (!melodixSupabaseReady) {
      state = state.copyWith(
        errorMessage:
            'Configura SUPABASE_URL y la clave anon/publishable en .env.',
      );
      return;
    }

    state = state.copyWith(busy: true, clearError: true);
    try {
      await _google.signIn();
      // Session update arrives via onAuthStateChange.
      if (!ref.mounted) return;
      final session = Supabase.instance.client.auth.currentSession;
      if (session != null) {
        await _guest.clear();
        if (!ref.mounted) return;
        state = AuthSession(
          status: AuthStatus.authenticated,
          user: session.user,
        );
      } else {
        state = state.copyWith(busy: false);
      }
    } on GoogleSignInException catch (e) {
      if (!ref.mounted) return;
      if (e.code == GoogleSignInExceptionCode.canceled) {
        state = state.copyWith(busy: false, clearError: true);
        return;
      }
      state = state.copyWith(
        busy: false,
        errorMessage: _friendlyAuthError(e),
      );
    } on AuthException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        busy: false,
        errorMessage: e.message.isNotEmpty
            ? e.message
            : 'Error al iniciar sesión con Google.',
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        busy: false,
        errorMessage: _friendlyAuthError(e),
      );
    }
  }

  Future<void> signInWithApple() async {
    if (!_apple.isAvailable) {
      state = state.copyWith(
        errorMessage: 'Sign in with Apple solo está disponible en iOS.',
      );
      return;
    }
    if (!melodixSupabaseReady) {
      state = state.copyWith(
        errorMessage:
            'Configura SUPABASE_URL y la clave anon/publishable en .env.',
      );
      return;
    }

    state = state.copyWith(busy: true, clearError: true);
    try {
      await _apple.signIn();
      if (!ref.mounted) return;
      final session = Supabase.instance.client.auth.currentSession;
      if (session != null) {
        await _guest.clear();
        if (!ref.mounted) return;
        state = AuthSession(
          status: AuthStatus.authenticated,
          user: session.user,
        );
      } else {
        state = state.copyWith(busy: false);
      }
    } on SignInWithAppleAuthorizationException catch (e) {
      if (!ref.mounted) return;
      if (e.code == AuthorizationErrorCode.canceled) {
        state = state.copyWith(busy: false, clearError: true);
        return;
      }
      state = state.copyWith(
        busy: false,
        errorMessage: 'No se pudo completar Sign in with Apple.',
      );
    } on AuthException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        busy: false,
        errorMessage: e.message.isNotEmpty
            ? e.message
            : 'Error al iniciar sesión con Apple.',
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        busy: false,
        errorMessage: _friendlyAuthError(e),
      );
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await _guest.clear();
      await _google.signOutLocal();
      if (melodixSupabaseReady) {
        await Supabase.instance.client.auth.signOut();
      }
      if (!ref.mounted) return;
      state = AuthSession.signedOut;
    } catch (e) {
      if (!ref.mounted) return;
      // Still leave the app in signed-out local mode.
      state = AuthSession.signedOut.copyWith(
        errorMessage: 'Sesión local cerrada; hubo un aviso al sincronizar.',
      );
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }

  String _friendlyAuthError(Object e) {
    final raw = e.toString();
    if (raw.contains('GOOGLE_WEB_CLIENT_ID') ||
        raw.contains('serverClientId') ||
        raw.contains('ID token')) {
      return 'Google OAuth aún no está configurado. '
          'Sigue docs/oauth-google-setup.md.';
    }
    if (raw.contains('network') || raw.contains('SocketException')) {
      return 'Sin conexión. Revisa tu red e inténtalo de nuevo.';
    }
    return 'No se pudo iniciar sesión. Inténtalo de nuevo.';
  }
}
