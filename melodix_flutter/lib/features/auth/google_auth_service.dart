import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/env.dart';

/// Native Google → Supabase `signInWithIdToken`.
///
/// Requires `GOOGLE_WEB_CLIENT_ID` in `.env` (Web client ID from Google Cloud,
/// also pasted into Supabase Auth → Google provider).
class GoogleAuthService {
  GoogleAuthService({GoogleSignIn? signIn}) : _signIn = signIn ?? GoogleSignIn.instance;

  final GoogleSignIn _signIn;
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    final webClientId = MelodixEnv.googleWebClientId;
    if (webClientId.isEmpty) {
      throw const AuthException(
        'Falta GOOGLE_WEB_CLIENT_ID en .env. '
        'Crea un cliente OAuth «Web» en Google Cloud y pégalo aquí.',
      );
    }
    await _signIn.initialize(
      serverClientId: webClientId,
      clientId: MelodixEnv.googleIosClientId.isEmpty
          ? null
          : MelodixEnv.googleIosClientId,
    );
    _initialized = true;
  }

  Future<void> signIn() async {
    await _ensureInitialized();

    if (!_signIn.supportsAuthenticate()) {
      throw const AuthException(
        'Google Sign-In interactivo no está disponible en esta plataforma.',
      );
    }

    const scopes = <String>['email', 'profile'];
    final account = await _signIn.authenticate(scopeHint: scopes);

    final authorization =
        await account.authorizationClient.authorizationForScopes(scopes) ??
            await account.authorizationClient.authorizeScopes(scopes);

    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw const AuthException(
        'Google no devolvió ID token. Revisa serverClientId (Web client ID).',
      );
    }

    await Supabase.instance.client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: authorization.accessToken,
    );
  }

  Future<void> signOutLocal() async {
    try {
      if (_initialized) {
        await _signIn.signOut();
      }
    } catch (_) {
      // Best-effort; Supabase session is source of truth.
    }
  }
}
