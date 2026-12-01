import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Env helpers for F1+. Missing keys are empty — Auth wires them in F2.
abstract final class MelodixEnv {
  static String _firstNonEmpty(List<String> keys) {
    for (final key in keys) {
      final value = dotenv.maybeGet(key)?.trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return '';
  }

  static String get supabaseUrl => _firstNonEmpty([
        'SUPABASE_URL',
        'EXPO_PUBLIC_SUPABASE_URL',
      ]);

  /// Anon / publishable key (client-safe). Prefer SUPABASE_PUBLISHABLE_KEY.
  static String get supabaseAnonKey => _firstNonEmpty([
        'SUPABASE_PUBLISHABLE_KEY',
        'SUPABASE_ANON_KEY',
        'EXPO_PUBLIC_SUPABASE_ANON_KEY',
      ]);

  /// Google Cloud OAuth **Web** client ID (used as serverClientId for ID tokens).
  static String get googleWebClientId => _firstNonEmpty([
        'GOOGLE_WEB_CLIENT_ID',
        'GOOGLE_SERVER_CLIENT_ID',
      ]);

  /// Optional iOS OAuth client ID (Google Cloud iOS type).
  static String get googleIosClientId => _firstNonEmpty([
        'GOOGLE_IOS_CLIENT_ID',
      ]);

  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseUrl.contains('YOUR_PROJECT_REF') &&
      !supabaseAnonKey.contains('YOUR_SUPABASE');

  static bool get hasGoogleWebClientId =>
      googleWebClientId.isNotEmpty &&
      !googleWebClientId.contains('YOUR_GOOGLE');
}
