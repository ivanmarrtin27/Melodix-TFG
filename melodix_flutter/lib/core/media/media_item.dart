import '../audio/playback_backend.dart';

/// Normalized media descriptor shared by catalog, search, and player UI.
class MediaItem {
  const MediaItem({
    required this.id,
    required this.title,
    required this.artist,
    this.artworkUrl,
    this.subtitle,
    this.providerId,
    this.youtubeVideoId,
    this.localUri,
    this.preferredBackend = PlaybackBackend.none,
  });

  /// Stable id within the source provider (Deezer track id, file path hash, …).
  final String id;
  final String title;
  final String artist;
  final String? artworkUrl;
  final String? subtitle;
  final String? providerId;

  /// Set when already resolved to a YouTube video (Path A).
  final String? youtubeVideoId;

  /// `file://` or authorized https URI for Path B — never a scraped YT stream.
  final String? localUri;

  final PlaybackBackend preferredBackend;

  MediaItem copyWith({
    String? id,
    String? title,
    String? artist,
    String? artworkUrl,
    String? subtitle,
    String? providerId,
    String? youtubeVideoId,
    String? localUri,
    PlaybackBackend? preferredBackend,
  }) {
    return MediaItem(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      subtitle: subtitle ?? this.subtitle,
      providerId: providerId ?? this.providerId,
      youtubeVideoId: youtubeVideoId ?? this.youtubeVideoId,
      localUri: localUri ?? this.localUri,
      preferredBackend: preferredBackend ?? this.preferredBackend,
    );
  }
}
