import '../../audio/playback_backend.dart';
import '../media_capabilities.dart';
import '../media_item.dart';
import '../media_provider.dart';

/// Path B placeholder — ready for just_audio + device scanner later.
///
/// Does **not** play or extract YouTube. Only user-owned / authorized files.
class LocalFileMediaStub implements LocalPlaybackSource {
  const LocalFileMediaStub();

  static const providerId = 'local_files';

  @override
  String get id => providerId;

  @override
  String get displayName => 'Archivos locales';

  @override
  Set<MediaCapability> get capabilities => {
        MediaCapability.playbackLocal,
      };

  @override
  Future<List<MediaItem>> listLocalItems() async {
    // Scanner not implemented this turn.
    return const [];
  }

  /// Factory helper for a future file picker / media store hit.
  static MediaItem fromLocalPath({
    required String id,
    required String title,
    required String artist,
    required String fileUri,
    String? artworkUrl,
  }) {
    return MediaItem(
      id: id,
      title: title,
      artist: artist,
      artworkUrl: artworkUrl,
      providerId: providerId,
      localUri: fileUri,
      preferredBackend: PlaybackBackend.localAudio,
    );
  }
}
