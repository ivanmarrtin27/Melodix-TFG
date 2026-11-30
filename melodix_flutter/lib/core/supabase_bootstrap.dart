import 'package:supabase_flutter/supabase_flutter.dart';

import 'env.dart';

/// True after a successful [bootstrapSupabase] call this process.
bool melodixSupabaseReady = false;

/// Optional init — F1 did not require a live project; F2 uses this.
Future<bool> bootstrapSupabase() async {
  if (!MelodixEnv.hasSupabaseConfig) {
    melodixSupabaseReady = false;
    return false;
  }
  await Supabase.initialize(
    url: MelodixEnv.supabaseUrl,
    publishableKey: MelodixEnv.supabaseAnonKey,
  );
  melodixSupabaseReady = true;
  return true;
}
