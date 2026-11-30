import 'package:supabase_flutter/supabase_flutter.dart';

/// Session identity for F2 routing and profile UI.
enum AuthStatus {
  loading,
  authenticated,
  guest,
  signedOut,
}

class AuthSession {
  const AuthSession({
    required this.status,
    this.user,
    this.errorMessage,
    this.busy = false,
  });

  final AuthStatus status;
  final User? user;
  final String? errorMessage;
  final bool busy;

  bool get canEnterApp =>
      status == AuthStatus.authenticated || status == AuthStatus.guest;

  bool get isLoading => status == AuthStatus.loading;

  AuthSession copyWith({
    AuthStatus? status,
    User? user,
    String? errorMessage,
    bool clearError = false,
    bool? busy,
    bool clearUser = false,
  }) {
    return AuthSession(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      busy: busy ?? this.busy,
    );
  }

  static const loading = AuthSession(status: AuthStatus.loading);
  static const signedOut = AuthSession(status: AuthStatus.signedOut);
  static const guest = AuthSession(status: AuthStatus.guest);
}
