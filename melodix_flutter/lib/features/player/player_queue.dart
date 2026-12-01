import '../music/models/track.dart';

/// Pure helpers for local playback queue + prefetch videoId.
///
/// Prefetch = next [Track.videoId] already known in memory — never a second
/// hidden WebView / scraped stream.
abstract final class PlayerQueueLogic {
  /// Next index, or `null` if at end / empty.
  static int? nextIndex(int currentIndex, int length) {
    if (length <= 0 || currentIndex < 0 || currentIndex >= length - 1) {
      return null;
    }
    return currentIndex + 1;
  }

  /// Previous index, or `null` if at start / empty.
  static int? previousIndex(int currentIndex, int length) {
    if (length <= 0 || currentIndex <= 0 || currentIndex >= length) {
      return null;
    }
    return currentIndex - 1;
  }

  /// Clamp [index] into `0..length-1`, or `null` when empty.
  static int? clampIndex(int index, int length) {
    if (length <= 0) return null;
    if (index < 0) return 0;
    if (index >= length) return length - 1;
    return index;
  }

  /// Current track at [currentIndex], or `null`.
  static Track? current(List<Track> tracks, int currentIndex) {
    final i = clampIndex(currentIndex, tracks.length);
    if (i == null) return null;
    return tracks[i];
  }

  /// Next track after [currentIndex], or `null`.
  static Track? nextTrack(List<Track> tracks, int currentIndex) {
    final i = nextIndex(currentIndex, tracks.length);
    if (i == null) return null;
    return tracks[i];
  }

  /// Prefetch target: next item's `videoId` while current plays.
  static String? prefetchVideoId(List<Track> tracks, int currentIndex) {
    return nextTrack(tracks, currentIndex)?.videoId;
  }

  /// Whether [tracks] already contains a resolved next videoId to warm.
  static bool hasPrefetch(List<Track> tracks, int currentIndex) {
    final id = prefetchVideoId(tracks, currentIndex);
    return id != null && id.isNotEmpty;
  }
}

/// Immutable queue snapshot (resolved YouTube tracks only).
class PlayerQueue {
  const PlayerQueue({
    this.tracks = const [],
    this.currentIndex = 0,
  });

  final List<Track> tracks;
  final int currentIndex;

  static const empty = PlayerQueue();

  bool get isEmpty => tracks.isEmpty;
  bool get isNotEmpty => tracks.isNotEmpty;

  Track? get current => PlayerQueueLogic.current(tracks, currentIndex);
  Track? get next => PlayerQueueLogic.nextTrack(tracks, currentIndex);
  String? get prefetchVideoId =>
      PlayerQueueLogic.prefetchVideoId(tracks, currentIndex);

  bool get canGoNext =>
      PlayerQueueLogic.nextIndex(currentIndex, tracks.length) != null;
  bool get canGoPrevious =>
      PlayerQueueLogic.previousIndex(currentIndex, tracks.length) != null;

  PlayerQueue copyWith({
    List<Track>? tracks,
    int? currentIndex,
  }) {
    final nextTracks = tracks ?? this.tracks;
    final rawIndex = currentIndex ?? this.currentIndex;
    final clamped = PlayerQueueLogic.clampIndex(rawIndex, nextTracks.length);
    return PlayerQueue(
      tracks: List<Track>.unmodifiable(nextTracks),
      currentIndex: clamped ?? 0,
    );
  }

  /// Replace queue and jump to [startIndex].
  factory PlayerQueue.fromTracks(
    List<Track> tracks, {
    int startIndex = 0,
  }) {
    final list = List<Track>.unmodifiable(tracks);
    final i = PlayerQueueLogic.clampIndex(startIndex, list.length) ?? 0;
    return PlayerQueue(tracks: list, currentIndex: i);
  }

  PlayerQueue advance() {
    final i = PlayerQueueLogic.nextIndex(currentIndex, tracks.length);
    if (i == null) return this;
    return copyWith(currentIndex: i);
  }

  PlayerQueue retreat() {
    final i = PlayerQueueLogic.previousIndex(currentIndex, tracks.length);
    if (i == null) return this;
    return copyWith(currentIndex: i);
  }

  PlayerQueue jumpTo(int index) {
    final i = PlayerQueueLogic.clampIndex(index, tracks.length);
    if (i == null) return empty;
    return copyWith(currentIndex: i);
  }
}
