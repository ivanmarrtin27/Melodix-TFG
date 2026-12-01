/// Domain / infrastructure errors for Melodix (pure Dart, no Flutter UI).
sealed class MelodixException implements Exception {
  const MelodixException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() =>
      code == null ? 'MelodixException: $message' : 'MelodixException($code): $message';
}

/// Network / HTTP failure talking to Deezer, Supabase, etc.
final class NetworkException extends MelodixException {
  const NetworkException(super.message, {super.code});
}

/// Auth / session problems (missing key, invalid JWT, guest blocked, …).
final class AuthException extends MelodixException {
  const AuthException(super.message, {super.code});
}

/// Search / catalog / resolve failures.
final class MediaException extends MelodixException {
  const MediaException(super.message, {super.code});
}

/// Playback path errors (IFrame or local). Never used to justify illegal extractors.
final class PlaybackException extends MelodixException {
  const PlaybackException(super.message, {super.code});
}

/// Configuration missing (env, secrets on server, …).
final class ConfigException extends MelodixException {
  const ConfigException(super.message, {super.code});
}
