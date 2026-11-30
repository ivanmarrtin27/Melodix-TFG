import 'package:audio_session/audio_session.dart';

/// Configures OS audio focus for Path B (local). Safe to call at startup.
///
/// YouTube IFrame manages its own WebView audio; this is for just_audio.
Future<void> configureMelodixAudioSession() async {
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());
}
