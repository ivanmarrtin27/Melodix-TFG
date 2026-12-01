// Deezer public API models — covers / metadata only (no full audio).

class DeezerCoverHit {
  const DeezerCoverHit({
    required this.title,
    required this.artist,
    required this.coverUrl,
    this.previewUrl,
    this.deezerTrackId,
    this.deezerAlbumId,
  });

  final String title;
  final String artist;
  final String coverUrl;
  final String? previewUrl;
  final int? deezerTrackId;
  final int? deezerAlbumId;
}

class DeezerArtistHit {
  const DeezerArtistHit({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String imageUrl;
}

class DeezerChartTrack {
  const DeezerChartTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.coverUrl,
    this.rank,
  });

  final String id;
  final String title;
  final String artist;
  final String coverUrl;

  /// Deezer popularity rank when available (higher = hotter).
  final int? rank;

  DeezerChartTrack copyWith({
    String? id,
    String? title,
    String? artist,
    String? coverUrl,
    int? rank,
  }) {
    return DeezerChartTrack(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      coverUrl: coverUrl ?? this.coverUrl,
      rank: rank ?? this.rank,
    );
  }
}

class DeezerAlbumHit {
  const DeezerAlbumHit({
    required this.id,
    required this.title,
    required this.artist,
    required this.coverUrl,
    this.releaseDate,
    this.recordType,
  });

  final String id;
  final String title;
  final String artist;
  final String coverUrl;

  /// ISO date `YYYY-MM-DD` when Deezer provides it.
  final String? releaseDate;

  /// Deezer `record_type`: album | single | ep (lowercase).
  final String? recordType;

  /// Etiqueta UI ES para álbum / single / EP.
  String get recordTypeLabel {
    switch ((recordType ?? '').toLowerCase()) {
      case 'single':
        return 'Single';
      case 'ep':
        return 'EP';
      case 'album':
        return 'Álbum';
      default:
        return 'Lanzamiento';
    }
  }
}
