import 'models/track.dart';
import 'models/youtube_search.dart';
import 'resolve_match.dart';
import 'youtube_search_service.dart';

class CatalogPlayItem {
  const CatalogPlayItem({
    required this.title,
    required this.artist,
    this.coverUrl,
  });

  final String title;
  final String artist;
  final String? coverUrl;
}

sealed class ResolvePlaybackResult {
  const ResolvePlaybackResult();
}

class ResolvePlaybackOk extends ResolvePlaybackResult {
  const ResolvePlaybackOk(this.track);
  final Track track;
}

class ResolvePlaybackErr extends ResolvePlaybackResult {
  const ResolvePlaybackErr(this.message);
  final String message;
}

class _YtHit implements MatchableSearchHit {
  _YtHit(this.result);
  final YoutubeSearchResult result;

  @override
  String get title => result.title;

  @override
  String get channelTitle => result.channelTitle;
}

/// Resolve Deezer catalog metadata → YouTube video via Edge Function.
/// Never falls back to unrelated demo tracks.
class ResolvePlaybackService {
  ResolvePlaybackService({YoutubeSearchService? searchService})
      : _search = searchService ?? YoutubeSearchService();

  final YoutubeSearchService _search;

  /// Search YouTube for exact title + artist. On empty/weak match → error only.
  Future<ResolvePlaybackResult> resolveTrackByTitleArtist(
    CatalogPlayItem item,
  ) async {
    final title = item.title.trim();
    final artist = item.artist.trim();
    if (title.isEmpty || artist.isEmpty) {
      return const ResolvePlaybackErr(
        'Faltan título o artista para buscar en YouTube.',
      );
    }

    final result = await _search.search('$title $artist', maxResults: 8);
    if (result is SearchInvokeErr) {
      return ResolvePlaybackErr(result.message);
    }
    final ok = result as SearchInvokeOk;
    final wrapped = ok.data.results.map(_YtHit.new).toList();
    final hit = pickBestSearchMatch(wrapped, title, artist);
    if (hit == null) {
      return ResolvePlaybackErr(
        'No se encontró «$title» de $artist en YouTube.',
      );
    }

    final mapped = mapSearchResultToTrack(hit.result);
    final cover = item.coverUrl?.trim();
    return ResolvePlaybackOk(
      Track(
        videoId: mapped.videoId,
        title: title,
        artist: artist,
        thumbnailUrl: (cover != null && cover.isNotEmpty)
            ? cover
            : mapped.thumbnailUrl,
      ),
    );
  }

  /// Resolve a list of catalog items. Skips failures; never substitutes demos.
  Future<List<Track>> resolveCatalogQueue(
    List<CatalogPlayItem> items, {
    int max = 12,
  }) async {
    final slice = items.take(max < 1 ? 1 : max).toList();
    final settled = await Future.wait(
      slice.map(resolveTrackByTitleArtist),
    );
    final tracks = <Track>[];
    for (final row in settled) {
      if (row is ResolvePlaybackOk) tracks.add(row.track);
    }
    return tracks;
  }
}
