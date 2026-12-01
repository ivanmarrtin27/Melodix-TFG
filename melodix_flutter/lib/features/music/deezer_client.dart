import 'package:http/http.dart' as http;

import 'cancel_token.dart';
import 'deezer_fetch.dart';
import 'models/deezer_models.dart';

/// Deezer public API helpers — covers / metadata / optional 30s preview only.
/// No full-track audio download. No API key required for basic search.
///
/// On web, requests go through JSONP ([deezer_fetch_web]) because Deezer
/// blocks CORS XHR/fetch from browsers.
class DeezerClient {
  DeezerClient({http.Client? httpClient})
      : _client = httpClient ?? http.Client();

  static const _api = 'https://api.deezer.com';

  /// Deezer genre id for Reggaeton charts.
  static const genreReggaeton = 122;

  final http.Client _client;

  void close() => _client.close();

  Future<Map<String, dynamic>?> _getJson(
    String path, {
    CancelToken? cancelToken,
  }) async {
    cancelToken?.throwIfCancelled();
    try {
      final json = await deezerGetJson('$_api$path');
      cancelToken?.throwIfCancelled();
      return json;
    } catch (_) {
      cancelToken?.throwIfCancelled();
      return null;
    }
  }

  static String? _pickCover(Map<String, dynamic>? album) {
    if (album == null) return null;
    return (album['cover_xl'] ??
            album['cover_big'] ??
            album['cover_medium'])
        as String?;
  }

  static String? _pickAlbumCover(Map<String, dynamic> album) {
    return (album['cover_xl'] ??
            album['cover_big'] ??
            album['cover_medium'])
        as String?;
  }

  static String? _pickArtistImage(Map<String, dynamic> artist) {
    return (artist['picture_xl'] ??
            artist['picture_big'] ??
            artist['picture_medium'])
        as String?;
  }

  static DeezerAlbumHit? _mapAlbumJson(
    Map<String, dynamic> item, {
    String? artistFallback,
  }) {
    final title = (item['title'] as String?)?.trim();
    final artistMap = item['artist'];
    final artistFromJson = artistMap is Map
        ? (artistMap['name'] as String?)?.trim()
        : null;
    final artist = artistFromJson ?? artistFallback?.trim();
    final coverUrl = _pickAlbumCover(item);
    final id = item['id'];
    if (title == null ||
        title.isEmpty ||
        artist == null ||
        artist.isEmpty ||
        coverUrl == null ||
        id == null) {
      return null;
    }
    final releaseDate = (item['release_date'] as String?)?.trim();
    final recordType = (item['record_type'] as String?)?.trim().toLowerCase();
    return DeezerAlbumHit(
      id: '$id',
      title: title,
      artist: artist,
      coverUrl: coverUrl,
      releaseDate: (releaseDate == null || releaseDate.isEmpty)
          ? null
          : releaseDate,
      recordType: (recordType == null || recordType.isEmpty) ? null : recordType,
    );
  }

  static DeezerArtistHit? _mapArtistJson(Map<String, dynamic> item) {
    final name = (item['name'] as String?)?.trim();
    final imageUrl = _pickArtistImage(item);
    final id = item['id'];
    if (name == null ||
        name.isEmpty ||
        imageUrl == null ||
        id == null) {
      return null;
    }
    return DeezerArtistHit(id: '$id', name: name, imageUrl: imageUrl);
  }

  static List<dynamic> _dataList(Map<String, dynamic>? json) {
    final data = json?['data'];
    return data is List ? data : const [];
  }

  /// Search a track by free text; returns first hit with a cover CDN URL.
  Future<DeezerCoverHit?> searchDeezerTrack(
    String query, {
    CancelToken? cancelToken,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return null;

    final json = await _getJson(
      '/search?q=${Uri.encodeQueryComponent(q)}&limit=5',
      cancelToken: cancelToken,
    );
    for (final raw in _dataList(json)) {
      if (raw is! Map) continue;
      final item = Map<String, dynamic>.from(raw);
      final album = item['album'];
      final albumMap =
          album is Map ? Map<String, dynamic>.from(album) : null;
      final coverUrl = _pickCover(albumMap);
      if (coverUrl == null || albumMap == null) continue;
      final artist = item['artist'];
      final artistName = artist is Map
          ? (artist['name'] as String?)?.trim()
          : null;
      return DeezerCoverHit(
        title: (item['title'] as String?)?.trim().isNotEmpty == true
            ? (item['title'] as String).trim()
            : q,
        artist: (artistName == null || artistName.isEmpty)
            ? 'Artista'
            : artistName,
        coverUrl: coverUrl,
        previewUrl: (item['preview'] as String?)?.isNotEmpty == true
            ? item['preview'] as String
            : null,
        deezerTrackId: item['id'] is int ? item['id'] as int : null,
        deezerAlbumId: albumMap['id'] is int ? albumMap['id'] as int : null,
      );
    }
    return null;
  }

  /// Search albums (good for Home “Novedades” / hero art).
  Future<DeezerCoverHit?> searchDeezerAlbum(
    String query, {
    CancelToken? cancelToken,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return null;

    final json = await _getJson(
      '/search/album?q=${Uri.encodeQueryComponent(q)}&limit=5',
      cancelToken: cancelToken,
    );
    for (final raw in _dataList(json)) {
      if (raw is! Map) continue;
      final item = Map<String, dynamic>.from(raw);
      final coverUrl = _pickAlbumCover(item);
      if (coverUrl == null) continue;
      final artist = item['artist'];
      final artistName = artist is Map
          ? (artist['name'] as String?)?.trim()
          : null;
      return DeezerCoverHit(
        title: (item['title'] as String?)?.trim().isNotEmpty == true
            ? (item['title'] as String).trim()
            : q,
        artist: (artistName == null || artistName.isEmpty)
            ? 'Artista'
            : artistName,
        coverUrl: coverUrl,
        deezerAlbumId: item['id'] is int ? item['id'] as int : null,
      );
    }
    return null;
  }

  /// Enrich title+artist with a Deezer cover when available.
  Future<String?> enrichCoverByTitleArtist(
    String title,
    String artist, {
    CancelToken? cancelToken,
  }) async {
    final query = 'track:"$title" artist:"$artist"';
    final hit = await searchDeezerTrack(query, cancelToken: cancelToken) ??
        await searchDeezerTrack('$artist $title', cancelToken: cancelToken);
    return hit?.coverUrl;
  }

  /// Chart artists (covers/metadata only — no audio).
  Future<List<DeezerArtistHit>> fetchChartArtists({
    int limit = 16,
    CancelToken? cancelToken,
  }) async {
    final capped = limit.clamp(1, 50);
    final json = await _getJson(
      '/chart/0/artists?limit=$capped',
      cancelToken: cancelToken,
    );
    final out = <DeezerArtistHit>[];
    for (final raw in _dataList(json)) {
      if (raw is! Map) continue;
      final mapped = _mapArtistJson(Map<String, dynamic>.from(raw));
      if (mapped != null) out.add(mapped);
    }
    return out;
  }

  /// Resolve a single artist by name (seed fallback when chart fails).
  Future<DeezerArtistHit?> searchDeezerArtist(
    String query, {
    CancelToken? cancelToken,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return null;

    final json = await _getJson(
      '/search/artist?q=${Uri.encodeQueryComponent(q)}&limit=3',
      cancelToken: cancelToken,
    );
    for (final raw in _dataList(json)) {
      if (raw is! Map) continue;
      final mapped = _mapArtistJson(Map<String, dynamic>.from(raw));
      if (mapped != null) return mapped;
    }
    return null;
  }

  /// Chart tracks for Home “Top canciones”.
  Future<List<DeezerChartTrack>> fetchChartTracks({
    int limit = 10,
    CancelToken? cancelToken,
  }) async {
    final capped = limit.clamp(1, 50);
    final json = await _getJson(
      '/chart/0/tracks?limit=$capped',
      cancelToken: cancelToken,
    );
    return _mapChartTracks(_dataList(json));
  }

  /// Recent albums for an artist (includes `release_date`).
  Future<List<DeezerAlbumHit>> fetchDeezerArtistAlbums(
    String artistId, {
    int limit = 6,
    CancelToken? cancelToken,
    String? artistName,
  }) async {
    final id = artistId.trim();
    if (id.isEmpty) return const [];

    final capped = limit.clamp(1, 25);
    final json = await _getJson(
      '/artist/${Uri.encodeComponent(id)}/albums?limit=$capped',
      cancelToken: cancelToken,
    );
    final out = <DeezerAlbumHit>[];
    for (final raw in _dataList(json)) {
      if (raw is! Map) continue;
      final mapped = _mapAlbumJson(
        Map<String, dynamic>.from(raw),
        artistFallback: artistName,
      );
      if (mapped != null) out.add(mapped);
    }
    return out;
  }

  /// Genre chart tracks (e.g. Reggaeton = 122).
  Future<List<DeezerChartTrack>> fetchGenreChartTracks(
    int genreId, {
    int limit = 25,
    CancelToken? cancelToken,
  }) async {
    final capped = limit.clamp(1, 50);
    final json = await _getJson(
      '/chart/$genreId/tracks?limit=$capped',
      cancelToken: cancelToken,
    );
    return _mapChartTracks(_dataList(json), includeRank: true);
  }

  /// Global chart albums (`/chart/0/albums`).
  Future<List<DeezerAlbumHit>> fetchChartAlbums({
    int limit = 20,
    CancelToken? cancelToken,
  }) async {
    final capped = limit.clamp(1, 50);
    final json = await _getJson(
      '/chart/0/albums?limit=$capped',
      cancelToken: cancelToken,
    );
    final out = <DeezerAlbumHit>[];
    for (final raw in _dataList(json)) {
      if (raw is! Map) continue;
      final mapped = _mapAlbumJson(Map<String, dynamic>.from(raw));
      if (mapped != null) out.add(mapped);
    }
    return out;
  }

  /// Genre chart albums.
  Future<List<DeezerAlbumHit>> fetchGenreChartAlbums(
    int genreId, {
    int limit = 12,
    CancelToken? cancelToken,
  }) async {
    final capped = limit.clamp(1, 50);
    final json = await _getJson(
      '/chart/$genreId/albums?limit=$capped',
      cancelToken: cancelToken,
    );
    final out = <DeezerAlbumHit>[];
    for (final raw in _dataList(json)) {
      if (raw is! Map) continue;
      final mapped = _mapAlbumJson(Map<String, dynamic>.from(raw));
      if (mapped != null) out.add(mapped);
    }
    return out;
  }

  /// Free-text album search (Home urban novedades).
  Future<List<DeezerAlbumHit>> searchDeezerAlbums(
    String query, {
    int limit = 8,
    CancelToken? cancelToken,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return const [];

    final capped = limit.clamp(1, 25);
    final json = await _getJson(
      '/search/album?q=${Uri.encodeQueryComponent(q)}&limit=$capped',
      cancelToken: cancelToken,
    );
    final out = <DeezerAlbumHit>[];
    for (final raw in _dataList(json)) {
      if (raw is! Map) continue;
      final mapped = _mapAlbumJson(Map<String, dynamic>.from(raw));
      if (mapped != null) out.add(mapped);
    }
    return out;
  }

  /// Free-text track search (urban / genre lists).
  Future<List<DeezerChartTrack>> searchDeezerTracks(
    String query, {
    int limit = 12,
    CancelToken? cancelToken,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return const [];

    final capped = limit.clamp(1, 40);
    final json = await _getJson(
      '/search?q=${Uri.encodeQueryComponent(q)}&limit=$capped',
      cancelToken: cancelToken,
    );
    return _mapChartTracks(_dataList(json), includeRank: true);
  }

  /// Album track list (metadata only — play via YouTube resolve).
  Future<List<DeezerChartTrack>> fetchDeezerAlbumTracks(
    String albumId, {
    CancelToken? cancelToken,
  }) async {
    final id = albumId.trim();
    if (id.isEmpty) return const [];

    final json = await _getJson(
      '/album/${Uri.encodeComponent(id)}/tracks?limit=40',
      cancelToken: cancelToken,
    );
    final out = <DeezerChartTrack>[];
    for (final raw in _dataList(json)) {
      if (raw is! Map) continue;
      final item = Map<String, dynamic>.from(raw);
      final title = (item['title'] as String?)?.trim();
      final artistMap = item['artist'];
      final artist = artistMap is Map
          ? ((artistMap['name'] as String?)?.trim() ?? 'Artista')
          : 'Artista';
      final trackId = item['id'];
      if (title == null || title.isEmpty || trackId == null) continue;
      out.add(
        DeezerChartTrack(
          id: '$trackId',
          title: title,
          artist: artist,
          coverUrl: '',
        ),
      );
    }
    return out;
  }

  static List<DeezerChartTrack> _mapChartTracks(
    List<dynamic> data, {
    bool includeRank = false,
  }) {
    final out = <DeezerChartTrack>[];
    for (final raw in data) {
      if (raw is! Map) continue;
      final item = Map<String, dynamic>.from(raw);
      final title = (item['title'] as String?)?.trim();
      final artistMap = item['artist'];
      final artist = artistMap is Map
          ? (artistMap['name'] as String?)?.trim()
          : null;
      final album = item['album'];
      final albumMap =
          album is Map ? Map<String, dynamic>.from(album) : null;
      final coverUrl = _pickCover(albumMap);
      final id = item['id'];
      if (title == null ||
          title.isEmpty ||
          artist == null ||
          artist.isEmpty ||
          coverUrl == null ||
          id == null) {
        continue;
      }
      out.add(
        DeezerChartTrack(
          id: '$id',
          title: title,
          artist: artist,
          coverUrl: coverUrl,
          rank: includeRank && item['rank'] is int
              ? item['rank'] as int
              : null,
        ),
      );
    }
    return out;
  }
}
