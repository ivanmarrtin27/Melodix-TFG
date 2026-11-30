import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/audio/audio_session_bootstrap.dart';
import 'core/supabase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    try {
      await dotenv.load(fileName: '.env.example');
    } catch (_) {
      // F1 runs without env; music search / Auth need a real `.env`.
    }
  }

  await bootstrapSupabase();

  try {
    await configureMelodixAudioSession();
  } catch (_) {
    // Desktop/tests may lack platform audio plugins — ignore.
  }

  runApp(const ProviderScope(child: MelodixApp()));
}
