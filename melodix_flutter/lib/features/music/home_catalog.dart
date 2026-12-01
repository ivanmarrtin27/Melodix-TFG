import 'package:flutter/foundation.dart';

import 'cancel_token.dart';
import 'deezer_client.dart';
import 'home_brand.dart';
import 'models/deezer_models.dart';

class HomeCatalog {
  const HomeCatalog({
    required this.forYouReleases,
    required this.urbanAlbums,
    required this.urbanTracks,
    required this.topTracks,
    required this.top50Tracks,
    required this.artists,
    required this.heroAlbum,
    required this.loadedAt,
  });

  /// «Para ti · urbano» — álbumes, singles y EPs (Deezer real).
  final List<DeezerAlbumHit> forYouReleases;

  /// «Novedades» — lanzamientos frescos (álbum / single / EP).
  final List<DeezerAlbumHit> urbanAlbums;
  final List<DeezerChartTrack> urbanTracks;
  final List<DeezerChartTrack> topTracks;
  final List<DeezerChartTrack> top50Tracks;
  final List<DeezerArtistHit> artists;
  final DeezerAlbumHit? heroAlbum;
  final int loadedAt;
}

/// Queries frescas — “esta semana / este año”, no catálogo estático.
const freshAlbumQueries = <String>[
  'reggaeton 2025',
  'reggaeton 2026',
  'trap latino 2025',
  'urbano español 2025',
  'dembow 2025',
  'musica urbana 2025',
  'latin singles 2025',
  'perreo 2025',
];

const freshTrackQueries = <String>[
  'reggaeton 2025',
  'reggaeton 2026',
  'trap latino 2025',
  'trap español 2025',
  'urbano español 2025',
  'dembow 2025',
  'perreo 2025',
];

/// Top 50 urbano: géneros + hot seeds.
final top50UrbanQueries = <String>[
  'reggaeton',
  'trap latino',
  'trap español',
  'urbano español',
  'dembow',
  ...urbanHotArtists,
];

/// Web JSONP: fewer queries, still enough to fill rails.
const _webAlbumQueries = <String>[
  'reggaeton 2025',
  'trap latino 2025',
  'urbano español 2025',
  'dembow 2025',
  'musica urbana 2025',
];

const emptyHomeCatalog = HomeCatalog(
  forYouReleases: [],
  urbanAlbums: [],
  urbanTracks: [],
  topTracks: [],
  top50Tracks: [],
  artists: [],
  heroAlbum: null,
  loadedAt: 0,
);

/// Home catalog loader — urbano ES/LATAM fresco.
class HomeCatalogService {
  HomeCatalogService({DeezerClient? deezer})
      : _deezer = deezer ?? DeezerClient();

  final DeezerClient _deezer;

  int _compareAlbumsFresh(DeezerAlbumHit a, DeezerAlbumHit b) {
    final brand =
        urbanRankScore(a.title, a.artist) - urbanRankScore(b.title, b.artist);
    final fa = releaseFreshnessScore(a.releaseDate);
    final fb = releaseFreshnessScore(b.releaseDate);
    if (fa != fb) return fa - fb;
    return brand;
  }

  int _compareTracksFresh(DeezerChartTrack a, DeezerChartTrack b) {
    final brand =
        urbanRankScore(a.title, a.artist) - urbanRankScore(b.title, b.artist);
    if (brand != 0) return brand;
    return (b.rank ?? 0) - (a.rank ?? 0);
  }

  int _compareAlbumsBrandFirst(DeezerAlbumHit a, DeezerAlbumHit b) {
    final brand =
        urbanRankScore(a.title, a.artist) - urbanRankScore(b.title, b.artist);
    if (brand != 0) return brand;
    return releaseFreshnessScore(a.releaseDate) -
        releaseFreshnessScore(b.releaseDate);
  }

  List<DeezerAlbumHit> _dedupeAlbums(List<DeezerAlbumHit> items) {
    final seen = <String>{};
    final out = <DeezerAlbumHit>[];
    for (final item in items) {
      if (seen.contains(item.id)) continue;
      if (!isOnBrandHomeItem(item.title, item.artist)) continue;
      seen.add(item.id);
      out.add(item);
    }
    out.sort(_compareAlbumsFresh);
    return out;
  }

  List<DeezerAlbumHit> _dedupeAlbumsBrandFirst(List<DeezerAlbumHit> items) {
    final seen = <String>{};
    final out = <DeezerAlbumHit>[];
    for (final item in items) {
      if (seen.contains(item.id)) continue;
      if (!isOnBrandHomeItem(item.title, item.artist)) continue;
      seen.add(item.id);
      out.add(item);
    }
    out.sort(_compareAlbumsBrandFirst);
    return out;
  }

  List<DeezerChartTrack> _dedupeTracks(List<DeezerChartTrack> items) {
    final seen = <String>{};
    final out = <DeezerChartTrack>[];
    for (final item in items) {
      if (seen.contains(item.id)) continue;
      if (!isOnBrandHomeItem(item.title, item.artist)) continue;
      seen.add(item.id);
      out.add(item);
    }
    out.sort(_compareTracksFresh);
    return out;
  }

  /// Prefer a balanced mix of álbum / single / EP when Deezer sends types.
  List<DeezerAlbumHit> _balanceRecordTypes(
    List<DeezerAlbumHit> items, {
    int limit = 24,
  }) {
    if (items.isEmpty) return const [];
    final albums = <DeezerAlbumHit>[];
    final singles = <DeezerAlbumHit>[];
    final eps = <DeezerAlbumHit>[];
    final other = <DeezerAlbumHit>[];
    for (final item in items) {
      switch ((item.recordType ?? '').toLowerCase()) {
        case 'single':
          singles.add(item);
        case 'ep':
          eps.add(item);
        case 'album':
          albums.add(item);
        default:
          other.add(item);
      }
    }

    final out = <DeezerAlbumHit>[];
    final seen = <String>{};
    void take(List<DeezerAlbumHit> src, int n) {
      var added = 0;
      for (final item in src) {
        if (added >= n || out.length >= limit) return;
        if (seen.contains(item.id)) continue;
        seen.add(item.id);
        out.add(item);
        added++;
      }
    }

    // Round-robin buckets so the rail isn't only albums or only singles.
    final per = (limit / 3).ceil().clamp(1, limit);
    take(albums, per);
    take(singles, per);
    take(eps, per);
    take(other, limit);
    take(albums, limit);
    take(singles, limit);
    take(eps, limit);
    return out.take(limit).toList();
  }

  Future<List<DeezerAlbumHit>> _loadUrbanAlbums(
    List<DeezerArtistHit> hotArtists, {
    CancelToken? cancelToken,
  }) async {
    final artistAlbumBatches = await Future.wait(
      hotArtists.take(16).map(
            (a) => _deezer.fetchDeezerArtistAlbums(
              a.id,
              limit: 8,
              cancelToken: cancelToken,
              artistName: a.name,
            ),
          ),
    );

    final freshBatches = await Future.wait(
      freshAlbumQueries.map(
        (q) => _deezer.searchDeezerAlbums(
          q,
          limit: 10,
          cancelToken: cancelToken,
        ),
      ),
    );
    final genreAlbums = await _deezer.fetchGenreChartAlbums(
      DeezerClient.genreReggaeton,
      limit: 40,
      cancelToken: cancelToken,
    );
    final globalAlbums = await _deezer.fetchChartAlbums(
      limit: 30,
      cancelToken: cancelToken,
    );

    return _dedupeAlbums([
      ...artistAlbumBatches.expand((e) => e),
      ...freshBatches.expand((e) => e),
      ...genreAlbums,
      ...globalAlbums,
    ]).take(40).toList();
  }

  Future<List<DeezerChartTrack>> _loadUrbanTracks({
    CancelToken? cancelToken,
    int limit = 28,
  }) async {
    final seedQueries = urbanHotArtists.take(14).toList();
    final freshBatches = await Future.wait(
      freshTrackQueries.map(
        (q) => _deezer.searchDeezerTracks(
          q,
          limit: 8,
          cancelToken: cancelToken,
        ),
      ),
    );
    final seedBatches = await Future.wait(
      seedQueries.map(
        (q) => _deezer.searchDeezerTracks(
          q,
          limit: 6,
          cancelToken: cancelToken,
        ),
      ),
    );
    final genreTracks = await _deezer.fetchGenreChartTracks(
      DeezerClient.genreReggaeton,
      limit: 40,
      cancelToken: cancelToken,
    );

    return _dedupeTracks([
      ...genreTracks,
      ...freshBatches.expand((e) => e),
      ...seedBatches.expand((e) => e),
    ]).take(limit).toList();
  }

  Future<List<DeezerChartTrack>> _loadTop50Tracks({
    CancelToken? cancelToken,
  }) async {
    final batches = await Future.wait(
      top50UrbanQueries.map(
        (q) => _deezer.searchDeezerTracks(
          q,
          limit: 8,
          cancelToken: cancelToken,
        ),
      ),
    );
    final genreTracks = await _deezer.fetchGenreChartTracks(
      DeezerClient.genreReggaeton,
      limit: 40,
      cancelToken: cancelToken,
    );
    return _dedupeTracks([
      ...genreTracks,
      ...batches.expand((e) => e),
    ]).take(50).toList();
  }

  Future<List<DeezerArtistHit>> _loadSeedArtists({
    CancelToken? cancelToken,
  }) async {
    final ordered = <String>[
      ...urbanHotArtists,
      ...urbanSeedArtists.where(
        (name) => !urbanHotArtists.any(
          (h) => h.toLowerCase() == name.toLowerCase(),
        ),
      ),
    ];
    final uniqueNames = <String>{...ordered}.take(24).toList();
    final hits = await Future.wait(
      uniqueNames.map(
        (name) => _deezer.searchDeezerArtist(
          name,
          cancelToken: cancelToken,
        ),
      ),
    );
    final seen = <String>{};
    final out = <DeezerArtistHit>[];
    for (final hit in hits) {
      if (hit == null || seen.contains(hit.id)) continue;
      seen.add(hit.id);
      out.add(hit);
    }
    return out.take(18).toList();
  }

  DeezerAlbumHit? _pickHero(List<DeezerAlbumHit> urbanAlbums) {
    for (final a in urbanAlbums) {
      if (urbanRankScore(a.title, a.artist) == 0 &&
          releaseFreshnessScore(a.releaseDate) < 540) {
        return a;
      }
    }
    for (final a in urbanAlbums) {
      if (urbanRankScore(a.title, a.artist) == 0) return a;
    }
    return urbanAlbums.isNotEmpty ? urbanAlbums.first : null;
  }

  HomeCatalog _assemble({
    required List<DeezerAlbumHit> rawAlbums,
    required List<DeezerChartTrack> urbanTracks,
    required List<DeezerChartTrack> chartTracks,
    required List<DeezerArtistHit> artists,
    List<DeezerChartTrack>? top50Override,
  }) {
    final forYouPool = _dedupeAlbumsBrandFirst(rawAlbums);
    final novedadesPool = _dedupeAlbums(rawAlbums);
    final forYou = _balanceRecordTypes(forYouPool, limit: 24);
    final novedades = novedadesPool.take(24).toList();
    final tracks = urbanTracks.isNotEmpty ? urbanTracks : chartTracks;
    final top50 = top50Override ??
        _dedupeTracks([...urbanTracks, ...chartTracks]).take(50).toList();

    return HomeCatalog(
      forYouReleases: forYou,
      urbanAlbums: novedades,
      urbanTracks: tracks.take(16).toList(),
      topTracks: chartTracks.take(12).toList(),
      top50Tracks: top50,
      artists: artists.take(18).toList(),
      heroAlbum: _pickHero(
        novedades.isNotEmpty ? novedades : forYou,
      ),
      loadedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Web JSONP — charts + un puñado de búsquedas de álbumes (sin saturar).
  Future<HomeCatalog> _fetchHomeCatalogWeb({CancelToken? cancelToken}) async {
    final albumResults = await Future.wait([
      _deezer.fetchGenreChartAlbums(
        DeezerClient.genreReggaeton,
        limit: 40,
        cancelToken: cancelToken,
      ),
      _deezer.fetchChartAlbums(limit: 30, cancelToken: cancelToken),
      ..._webAlbumQueries.map(
        (q) => _deezer.searchDeezerAlbums(
          q,
          limit: 10,
          cancelToken: cancelToken,
        ),
      ),
    ]);

    final trackResults = await Future.wait([
      _deezer.fetchGenreChartTracks(
        DeezerClient.genreReggaeton,
        limit: 40,
        cancelToken: cancelToken,
      ),
      _deezer.fetchChartTracks(limit: 30, cancelToken: cancelToken),
      _deezer.fetchChartArtists(limit: 18, cancelToken: cancelToken),
    ]);

    final rawAlbums = albumResults.expand((e) => e).toList();
    final urbanTracks = _dedupeTracks(trackResults[0] as List<DeezerChartTrack>);
    final chartTracks = _dedupeTracks(trackResults[1] as List<DeezerChartTrack>);
    final artists = trackResults[2] as List<DeezerArtistHit>;

    return _assemble(
      rawAlbums: rawAlbums,
      urbanTracks: urbanTracks,
      chartTracks: chartTracks,
      artists: artists,
    );
  }

  Future<HomeCatalog> fetchHomeCatalog({CancelToken? cancelToken}) async {
    try {
      if (kIsWeb) {
        final catalog = await _fetchHomeCatalogWeb(cancelToken: cancelToken);
        if (catalog.forYouReleases.isEmpty &&
            catalog.urbanAlbums.isEmpty &&
            catalog.urbanTracks.isEmpty &&
            catalog.top50Tracks.isEmpty &&
            catalog.artists.isEmpty) {
          throw StateError('Deezer vacío: sin datos de catálogo.');
        }
        return catalog;
      }

      final artists = await _loadSeedArtists(cancelToken: cancelToken);
      final hotResolved = artists
          .where(
            (a) => urbanHotArtists.any(
              (h) =>
                  a.name.toLowerCase().contains(h.toLowerCase()) ||
                  h.toLowerCase().contains(a.name.toLowerCase()),
            ),
          )
          .toList();

      final results = await Future.wait([
        _loadUrbanAlbums(
          hotResolved.isNotEmpty ? hotResolved : artists,
          cancelToken: cancelToken,
        ),
        _loadUrbanTracks(cancelToken: cancelToken, limit: 28),
        _loadTop50Tracks(cancelToken: cancelToken),
      ]);

      final urbanAlbums = results[0] as List<DeezerAlbumHit>;
      final urbanTracks = results[1] as List<DeezerChartTrack>;
      final top50Tracks = results[2] as List<DeezerChartTrack>;

      final List<DeezerChartTrack> topTracks;
      if (urbanTracks.length > 8) {
        final end = urbanTracks.length < 20 ? urbanTracks.length : 20;
        topTracks = urbanTracks.sublist(8, end);
      } else {
        topTracks = urbanTracks.take(12).toList();
      }

      final catalog = _assemble(
        rawAlbums: urbanAlbums,
        urbanTracks: urbanTracks,
        chartTracks: topTracks,
        artists: artists,
        top50Override: top50Tracks,
      );

      if (catalog.forYouReleases.isEmpty &&
          catalog.urbanAlbums.isEmpty &&
          catalog.urbanTracks.isEmpty &&
          catalog.top50Tracks.isEmpty &&
          catalog.artists.isEmpty) {
        throw StateError('Deezer vacío: sin datos de catálogo.');
      }

      return catalog;
    } on CancelledException {
      rethrow;
    }
  }
}
