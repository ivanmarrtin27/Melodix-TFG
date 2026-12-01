import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';

/// Configures OS audio focus for Path B (local). Safe to call at startup.
///
/// YouTube IFrame manages its own WebView audio; this is for just_audio.
/// Skipped on web — no native audio session, and it must not block [runApp].
Future<void> configureMelodixAudioSession() async {
  if (kIsWeb) return;

  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());
}
