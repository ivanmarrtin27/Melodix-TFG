import '../../../features/music/deezer_client.dart';
import '../../../features/music/models/deezer_models.dart';
import '../../audio/playback_backend.dart';
import '../media_capabilities.dart';
import '../media_item.dart';
import '../media_provider.dart';

/// Wraps existing [DeezerClient] as catalog + metadata search + artwork.
///
/// Does **not** expose Deezer full audio — covers/charts/metadata only.
class DeezerMediaAdapter
    implements CatalogProvider, SearchProvider, ArtworkProvider {
  DeezerMediaAdapter(this._client);

  final DeezerClient _client;

  static const providerId = 'deezer';

  @override
  String get id => providerId;

  @override
  String get displayName => 'Deezer';

  @override
  Set<MediaCapability> get capabilities => {
        MediaCapability.catalog,
        MediaCapability.search,
        MediaCapability.artwork,
      };

  @override
  Future<List<MediaItem>> topTracks({int limit = 20}) async {
    final tracks = await _client.fetchChartTracks(limit: limit);
    return tracks.map(_mapTrack).toList(growable: false);
  }

  @override
  Future<List<MediaItem>> search(String query, {int limit = 15}) async {
    final tracks = await _client.searchDeezerTracks(query, limit: limit);
    return tracks.map(_mapTrack).toList(growable: false);
  }

  @override
  Future<String?> artworkFor(MediaItem item) async {
    if (item.artworkUrl != null && item.artworkUrl!.isNotEmpty) {
      return item.artworkUrl;
    }
    return null;
  }

  static MediaItem _mapTrack(DeezerChartTrack track) {
    return MediaItem(
      id: track.id,
      title: track.title,
      artist: track.artist,
      artworkUrl: track.coverUrl,
      providerId: providerId,
      // Catalog hits still need YouTube resolve → IFrame (Path A) in F5.
      preferredBackend: PlaybackBackend.youtubeIframe,
    );
  }
}
