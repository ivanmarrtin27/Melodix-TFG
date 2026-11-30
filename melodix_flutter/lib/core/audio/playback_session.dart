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
  });

  final PlaybackState state;
  final MediaItem? media;
  final PlaybackBackend backend;
  final String? errorMessage;

  static const idle = PlaybackSession();

  bool get hasMedia => media != null;

  PlaybackSession copyWith({
    PlaybackState? state,
    MediaItem? media,
    bool clearMedia = false,
    PlaybackBackend? backend,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PlaybackSession(
      state: state ?? this.state,
      media: clearMedia ? null : (media ?? this.media),
      backend: backend ?? this.backend,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
