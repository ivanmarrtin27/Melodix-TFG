import 'package:just_audio/just_audio.dart';

/// Thin wrapper around [AudioPlayer] for Path B (local / authorized URIs).
///
/// **Never** feed scraped YouTube URLs here. Catalog streaming uses IFrame (F5).
class LocalAudioEngine {
  LocalAudioEngine({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  AudioPlayer get player => _player;

  Future<Duration?> loadAuthorizedUri(Uri uri) {
    return _player.setAudioSource(AudioSource.uri(uri));
  }

  Future<void> play() => _player.play();

  Future<void> pause() => _player.pause();

  Future<void> stop() => _player.stop();

  Future<void> dispose() => _player.dispose();
}
