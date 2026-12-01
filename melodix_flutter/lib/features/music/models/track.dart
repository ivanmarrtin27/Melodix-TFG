/// Queue item for the YouTube IFrame player.
class Track {
  const Track({
    required this.videoId,
    required this.title,
    required this.artist,
    this.thumbnailUrl,
  });

  final String videoId;
  final String title;
  final String artist;

  /// Optional art URL; defaults to YouTube hqdefault thumbnail in the player.
  final String? thumbnailUrl;

  Track copyWith({
    String? videoId,
    String? title,
    String? artist,
    String? thumbnailUrl,
  }) {
    return Track(
      videoId: videoId ?? this.videoId,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
    );
  }
}

enum PlayerStatus {
  idle,
  loading,
  playing,
  paused,
  buffering,
  ended,
  error,
}

enum PlayerUiMode { mini, full }

/// Full-player visual focus: dominant cover art vs dominant YouTube IFrame.
enum PlayerVisualMode { cover, video }
