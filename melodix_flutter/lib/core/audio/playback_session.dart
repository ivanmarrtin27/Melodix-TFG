import '../media/media_item.dart';
import 'playback_backend.dart';
import 'playback_state.dart';

/// Snapshot owned by [PlaybackController].
class PlaybackSession {
  const PlaybackSession({
    this.state = PlaybackState.idle,
    this.media,
    this.backend = PlaybackBackend.none,
    this.errorMessage,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  final PlaybackState state;
  final MediaItem? media;
  final PlaybackBackend backend;
  final String? errorMessage;
  final Duration position;
  final Duration duration;

  static const idle = PlaybackSession();

  bool get hasMedia => media != null;

  double get progress {
    final totalMs = duration.inMilliseconds;
    if (totalMs <= 0) return 0;
    return (position.inMilliseconds / totalMs).clamp(0.0, 1.0);
  }

  PlaybackSession copyWith({
    PlaybackState? state,
    MediaItem? media,
    bool clearMedia = false,
    PlaybackBackend? backend,
    String? errorMessage,
    bool clearError = false,
    Duration? position,
    Duration? duration,
  }) {
    return PlaybackSession(
      state: state ?? this.state,
      media: clearMedia ? null : (media ?? this.media),
      backend: backend ?? this.backend,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      position: position ?? this.position,
      duration: duration ?? this.duration,
    );
  }
}
