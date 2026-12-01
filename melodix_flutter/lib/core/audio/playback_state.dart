/// Unified playback state machine for IFrame (F5) and local just_audio (Path B).
enum PlaybackState {
  idle,
  loading,
  buffering,
  ready,
  playing,
  paused,
  completed,
  error,
}

extension PlaybackStateX on PlaybackState {
  bool get isActive =>
      this == PlaybackState.playing ||
      this == PlaybackState.paused ||
      this == PlaybackState.buffering ||
      this == PlaybackState.ready ||
      this == PlaybackState.loading;

  bool get canTogglePlayPause =>
      this == PlaybackState.playing ||
      this == PlaybackState.paused ||
      this == PlaybackState.ready;
}
