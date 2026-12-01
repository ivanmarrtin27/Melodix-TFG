import '../../../features/music/youtube_search_service.dart';
import '../../audio/playback_backend.dart';
import '../../errors.dart';
import '../media_capabilities.dart';
import '../media_item.dart';
import '../media_provider.dart';

/// Authorized YouTube Data API search via Edge Function (never client key).
class YoutubeSearchAdapter implements SearchProvider, IframePlaybackSource {
  YoutubeSearchAdapter(this._service);

  final YoutubeSearchService _service;

  static const providerId = 'youtube_data_api';

  @override
  String get id => providerId;

  @override
  String get displayName => 'YouTube';

  @override
  Set<MediaCapability> get capabilities => {
        MediaCapability.search,
        MediaCapability.playbackIframe,
      };

  @override
  Future<List<MediaItem>> search(String query, {int limit = 15}) async {
    final result = await _service.search(query, maxResults: limit);
    switch (result) {
      case SearchInvokeOk(:final data):
        return data.results
            .where((r) => r.videoId.isNotEmpty)
            .map(
              (r) => MediaItem(
                id: r.videoId,
                title: decodeHtmlEntities(r.title),
                artist: decodeHtmlEntities(r.channelTitle),
                artworkUrl: r.thumbnailUrl,
                providerId: providerId,
                youtubeVideoId: r.videoId,
                preferredBackend: PlaybackBackend.youtubeIframe,
              ),
            )
            .toList(growable: false);
      case SearchInvokeErr(:final code, :final message):
        throw MediaException(message, code: code);
    }
  }

  @override
  Future<MediaItem?> resolveForIframe(MediaItem item) async {
    if (item.youtubeVideoId != null && item.youtubeVideoId!.isNotEmpty) {
      return item.copyWith(preferredBackend: PlaybackBackend.youtubeIframe);
    }
    // Resolve by title+artist search — F5 will prefer ResolvePlaybackService.
    final q = '${item.title} ${item.artist}'.trim();
    if (q.isEmpty) return null;
    final hits = await search(q, limit: 5);
    if (hits.isEmpty) return null;
    final best = hits.first;
    return item.copyWith(
      youtubeVideoId: best.youtubeVideoId,
      artworkUrl: item.artworkUrl ?? best.artworkUrl,
      preferredBackend: PlaybackBackend.youtubeIframe,
      providerId: providerId,
    );
  }
}
