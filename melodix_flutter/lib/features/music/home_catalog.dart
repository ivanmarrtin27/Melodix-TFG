import 'cancel_token.dart';
import 'deezer_client.dart';
import 'home_brand.dart';
import 'models/deezer_models.dart';

class HomeCatalog {
  const HomeCatalog({
    required this.urbanAlbums,
    required this.urbanTracks,
    required this.topTracks,
    required this.top50Tracks,
    required this.artists,
    required this.heroAlbum,
    required this.loadedAt,
  });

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

const emptyHomeCatalog = HomeCatalog(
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

  Future<List<DeezerAlbumHit>> _loadUrbanAlbums(
    List<DeezerArtistHit> hotArtists, {
    CancelToken? cancelToken,
  }) async {
    final artistAlbumBatches = await Future.wait(
      hotArtists.take(16).map(
            (a) => _deezer.fetchDeezerArtistAlbums(
              a.id,
              limit: 5,
              cancelToken: cancelToken,
              artistName: a.name,
            ),
          ),
    );

    final freshBatches = await Future.wait(
      freshAlbumQueries.map(
        (q) => _deezer.searchDeezerAlbums(
          q,
          limit: 6,
          cancelToken: cancelToken,
        ),
      ),
    );
    final genreAlbums = await _deezer.fetchGenreChartAlbums(
      DeezerClient.genreReggaeton,
      limit: 12,
      cancelToken: cancelToken,
    );

    return _dedupeAlbums([
      ...artistAlbumBatches.expand((e) => e),
      ...freshBatches.expand((e) => e),
      ...genreAlbums,
    ]).take(20).toList();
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
      limit: 30,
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

  Future<HomeCatalog> fetchHomeCatalog({CancelToken? cancelToken}) async {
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

    return HomeCatalog(
      urbanAlbums: urbanAlbums,
      urbanTracks: urbanTracks.take(16).toList(),
      topTracks: topTracks,
      top50Tracks: top50Tracks,
      artists: artists,
      heroAlbum: _pickHero(urbanAlbums),
      loadedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }
}
