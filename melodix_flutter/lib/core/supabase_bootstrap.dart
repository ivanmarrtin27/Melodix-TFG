import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'env.dart';

/// True after a successful [bootstrapSupabase] call this process.
bool melodixSupabaseReady = false;

/// Optional init — F1 did not require a live project; F2 uses this.
///
/// Never throws: a bad URL/key or network failure must not blank the app.
Future<bool> bootstrapSupabase() async {
  if (!MelodixEnv.hasSupabaseConfig) {
    melodixSupabaseReady = false;
    return false;
  }

  try {
    await Supabase.initialize(
      url: MelodixEnv.supabaseUrl,
      publishableKey: MelodixEnv.supabaseAnonKey,
    );
    melodixSupabaseReady = true;
    return true;
  } catch (e, st) {
    melodixSupabaseReady = false;
    debugPrint('Supabase bootstrap failed: $e\n$st');
    return false;
  }
}
