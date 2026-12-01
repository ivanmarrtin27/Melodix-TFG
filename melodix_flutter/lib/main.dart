import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/audio/audio_session_bootstrap.dart';
import 'core/supabase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Surface build errors instead of a silent white canvas (esp. web).
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
  };
  ErrorWidget.builder = (details) {
    return Material(
      color: const Color(0xFF0A0A0A),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Error de UI:\n${details.exceptionAsString()}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 13),
          ),
        ),
      ),
    );
  };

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
    // Desktop/tests/web may lack platform audio plugins — ignore.
  }

  runApp(const ProviderScope(child: MelodixApp()));
}
