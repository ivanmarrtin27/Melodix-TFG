import '../music/models/track.dart';

/// Cached YouTube metadata stored with favorites / playlist rows.
class LibraryTrackMeta {
  const LibraryTrackMeta({
    required this.videoId,
    required this.title,
    required this.channelTitle,
    this.thumbnailUrl,
  });

  final String videoId;
  final String title;
  final String channelTitle;
  final String? thumbnailUrl;

  factory LibraryTrackMeta.fromTrack(Track track) {
    return LibraryTrackMeta(
      videoId: track.videoId,
      title: track.title,
      channelTitle: track.artist,
      thumbnailUrl: track.thumbnailUrl,
    );
  }

  Track toTrack() {
    return Track(
      videoId: videoId,
      title: title,
      artist: channelTitle,
      thumbnailUrl: thumbnailUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        'videoId': videoId,
        'title': title,
        'channelTitle': channelTitle,
        'thumbnailUrl': thumbnailUrl,
      };

  factory LibraryTrackMeta.fromJson(Map<String, dynamic> json) {
    return LibraryTrackMeta(
      videoId: json['videoId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      channelTitle: json['channelTitle'] as String? ?? '',
      thumbnailUrl: json['thumbnailUrl'] as String?,
    );
  }
}

class FavoriteItem {
  const FavoriteItem({
    required this.id,
    required this.videoId,
    required this.title,
    required this.channelTitle,
    this.thumbnailUrl,
    required this.createdAt,
  });

  final String id;
  final String videoId;
  final String title;
  final String channelTitle;
  final String? thumbnailUrl;
  final DateTime createdAt;

  LibraryTrackMeta get meta => LibraryTrackMeta(
        videoId: videoId,
        title: title,
        channelTitle: channelTitle,
        thumbnailUrl: thumbnailUrl,
      );

  Track toTrack() => meta.toTrack();

  Map<String, dynamic> toJson() => {
        'id': id,
        'videoId': videoId,
        'title': title,
        'channelTitle': channelTitle,
        'thumbnailUrl': thumbnailUrl,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    return FavoriteItem(
      id: json['id'] as String? ?? '',
      videoId: json['videoId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      channelTitle: json['channelTitle'] as String? ?? '',
      thumbnailUrl: json['thumbnailUrl'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  factory FavoriteItem.fromSupabase(Map<String, dynamic> row) {
    return FavoriteItem(
      id: row['id'] as String,
      videoId: row['video_id'] as String,
      title: row['title'] as String? ?? '',
      channelTitle: row['channel_title'] as String? ?? '',
      thumbnailUrl: row['thumbnail_url'] as String?,
      createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}

class PlaylistSummary {
  const PlaylistSummary({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.trackCount = 0,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int trackCount;

  PlaylistSummary copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? trackCount,
  }) {
    return PlaylistSummary(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      trackCount: trackCount ?? this.trackCount,
    );
  }

  factory PlaylistSummary.fromSupabase(
    Map<String, dynamic> row, {
    int trackCount = 0,
  }) {
    return PlaylistSummary(
      id: row['id'] as String,
      name: row['name'] as String? ?? '',
      createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
          DateTime.now().toUtc(),
      updatedAt: DateTime.tryParse(row['updated_at'] as String? ?? '') ??
          DateTime.now().toUtc(),
      trackCount: trackCount,
    );
  }
}

class PlaylistTrackItem {
  const PlaylistTrackItem({
    required this.id,
    required this.playlistId,
    required this.videoId,
    required this.title,
    required this.channelTitle,
    this.thumbnailUrl,
    required this.position,
    required this.addedAt,
  });

  final String id;
  final String playlistId;
  final String videoId;
  final String title;
  final String channelTitle;
  final String? thumbnailUrl;
  final int position;
  final DateTime addedAt;

  LibraryTrackMeta get meta => LibraryTrackMeta(
        videoId: videoId,
        title: title,
        channelTitle: channelTitle,
        thumbnailUrl: thumbnailUrl,
      );

  Track toTrack() => meta.toTrack();

  Map<String, dynamic> toJson() => {
        'id': id,
        'playlistId': playlistId,
        'videoId': videoId,
        'title': title,
        'channelTitle': channelTitle,
        'thumbnailUrl': thumbnailUrl,
        'position': position,
        'addedAt': addedAt.toIso8601String(),
      };

  factory PlaylistTrackItem.fromJson(Map<String, dynamic> json) {
    return PlaylistTrackItem(
      id: json['id'] as String? ?? '',
      playlistId: json['playlistId'] as String? ?? '',
      videoId: json['videoId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      channelTitle: json['channelTitle'] as String? ?? '',
      thumbnailUrl: json['thumbnailUrl'] as String?,
      position: (json['position'] as num?)?.toInt() ?? 0,
      addedAt: DateTime.tryParse(json['addedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  factory PlaylistTrackItem.fromSupabase(Map<String, dynamic> row) {
    return PlaylistTrackItem(
      id: row['id'] as String,
      playlistId: row['playlist_id'] as String,
      videoId: row['video_id'] as String,
      title: row['title'] as String? ?? '',
      channelTitle: row['channel_title'] as String? ?? '',
      thumbnailUrl: row['thumbnail_url'] as String?,
      position: (row['position'] as num?)?.toInt() ?? 0,
      addedAt: DateTime.tryParse(row['added_at'] as String? ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}

/// Full local playlist blob (guest store); cloud uses separate track queries.
class LocalPlaylist {
  const LocalPlaylist({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.tracks = const [],
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<PlaylistTrackItem> tracks;

  PlaylistSummary toSummary() => PlaylistSummary(
        id: id,
        name: name,
        createdAt: createdAt,
        updatedAt: updatedAt,
        trackCount: tracks.length,
      );

  LocalPlaylist copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<PlaylistTrackItem>? tracks,
  }) {
    return LocalPlaylist(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tracks: tracks ?? this.tracks,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'tracks': tracks.map((t) => t.toJson()).toList(),
      };

  factory LocalPlaylist.fromJson(Map<String, dynamic> json) {
    final rawTracks = json['tracks'] as List<dynamic>? ?? const [];
    return LocalPlaylist(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      tracks: rawTracks
          .whereType<Map>()
          .map((e) => PlaylistTrackItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
