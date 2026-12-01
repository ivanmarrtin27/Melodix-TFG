import 'media_capabilities.dart';
import 'media_item.dart';

/// Base capability descriptor for a music/media source.
abstract interface class MediaProvider {
  String get id;
  String get displayName;
  Set<MediaCapability> get capabilities;
}

/// Text search (YouTube EF, Deezer metadata search, …).
abstract interface class SearchProvider implements MediaProvider {
  Future<List<MediaItem>> search(String query, {int limit = 15});
}

/// Charts / curated browse rails.
abstract interface class CatalogProvider implements MediaProvider {
  Future<List<MediaItem>> topTracks({int limit = 20});
}

/// Cover / image resolution helpers.
abstract interface class ArtworkProvider implements MediaProvider {
  /// Best-effort artwork URL for an already-known item.
  Future<String?> artworkFor(MediaItem item);
}

/// Path B — local files / authorized streams. Stub until scanner lands.
abstract interface class LocalPlaybackSource implements MediaProvider {
  /// Lists known local items (empty until library scanner is implemented).
  Future<List<MediaItem>> listLocalItems();
}

/// Path A — prepares / holds YouTube video ids for IFrame (F5).
abstract interface class IframePlaybackSource implements MediaProvider {
  /// Returns a [MediaItem] with [MediaItem.youtubeVideoId] filled when possible.
  Future<MediaItem?> resolveForIframe(MediaItem item);
}
