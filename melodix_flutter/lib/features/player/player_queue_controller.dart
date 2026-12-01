import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/playback_backend.dart';
import '../../core/audio/playback_controller.dart';
import '../../core/audio/playback_state.dart';
import '../../core/media/media_item.dart';
import '../music/models/track.dart';
import '../music/music_providers.dart';
import '../music/resolve_playback.dart';
import '../shell/now_playing_stub.dart';
import 'player_queue.dart';
import 'youtube_iframe_bridge.dart';

/// Orchestrates catalog resolve → local queue → official YouTube IFrame load.
class PlayerQueueController extends Notifier<PlayerQueue> {
  int _resolveGeneration = 0;
  final _rng = Random();

  @override
  PlayerQueue build() => PlayerQueue.empty;

  /// Optimistic chrome + resolve title/artist → videoId → IFrame.
  ///
  /// [siblings] become the queue after resolve (prefetch = next videoId).
  Future<void> playCatalogItems(
    List<CatalogPlayItem> siblings, {
    required int startIndex,
  }) async {
    if (siblings.isEmpty) return;
    final clamped = startIndex.clamp(0, siblings.length - 1);
    final focus = siblings[clamped];
    final gen = ++_resolveGeneration;

    _setChrome(
      title: focus.title,
      artist: focus.artist,
      coverUrl: focus.coverUrl,
      sourceId: 'catalog_$clamped',
      loading: true,
    );

    final resolve = ref.read(resolvePlaybackServiceProvider);
    final result = await resolve.resolveTrackByTitleArtist(focus);
    if (gen != _resolveGeneration || !ref.mounted) return;

    if (result is ResolvePlaybackErr) {
      ref.read(playbackControllerProvider.notifier).reportExternalState(
            PlaybackState.error,
            errorMessage: result.message,
          );
      return;
    }

    final ok = result as ResolvePlaybackOk;
    final seed = ok.track;
    state = PlayerQueue.fromTracks([seed], startIndex: 0);
    _applyCurrentToChromeAndIframe(seed);

    // Prefetch: resolve remaining siblings in background (no second WebView).
    unawaited(_prefetchSiblings(siblings, focusIndex: clamped, generation: gen));
  }

  Future<void> _prefetchSiblings(
    List<CatalogPlayItem> siblings, {
    required int focusIndex,
    required int generation,
  }) async {
    final resolve = ref.read(resolvePlaybackServiceProvider);
    final ordered = <CatalogPlayItem>[
      ...siblings.skip(focusIndex + 1),
      ...siblings.take(focusIndex),
    ];
    if (ordered.isEmpty) return;

    final resolved = await resolve.resolveCatalogQueue(ordered, max: 8);
    if (generation != _resolveGeneration || !ref.mounted) return;
    if (resolved.isEmpty) return;

    final current = state.current;
    if (current == null) return;

    final merged = <Track>[current, ...resolved];
    state = PlayerQueue.fromTracks(merged, startIndex: 0);
  }

  /// Play an already-resolved [Track] list (smoke / search later).
  void playTracks(List<Track> tracks, {int startIndex = 0}) {
    if (tracks.isEmpty) return;
    _resolveGeneration++;
    state = PlayerQueue.fromTracks(tracks, startIndex: startIndex);
    final current = state.current;
    if (current != null) {
      _applyCurrentToChromeAndIframe(current);
    }
  }

  Future<void> skipNext() async {
    final shuffleOn = ref.read(playerShuffleProvider);
    if (shuffleOn && state.tracks.length > 1) {
      final indices = List<int>.generate(state.tracks.length, (i) => i)
        ..remove(state.currentIndex);
      if (indices.isEmpty) return;
      final next = indices[_rng.nextInt(indices.length)];
      state = state.jumpTo(next);
    } else {
      if (!state.canGoNext) return;
      state = state.advance();
    }
    final current = state.current;
    if (current != null) {
      _applyCurrentToChromeAndIframe(current);
    }
  }

  /// Jump to a queue index (queue sheet).
  void playAt(int index) {
    if (state.isEmpty) return;
    state = state.jumpTo(index);
    final current = state.current;
    if (current != null) {
      _applyCurrentToChromeAndIframe(current);
    }
  }

  Future<void> skipPrevious() async {
    final session = ref.read(playbackControllerProvider);
    // Restart current if >3s in, else previous — common player UX.
    if (session.position.inSeconds >= 3) {
      ref.read(youtubeIframeBridgeProvider.notifier).seekTo(Duration.zero);
      return;
    }
    if (!state.canGoPrevious) {
      ref.read(youtubeIframeBridgeProvider.notifier).seekTo(Duration.zero);
      return;
    }
    state = state.retreat();
    final current = state.current;
    if (current != null) {
      _applyCurrentToChromeAndIframe(current);
    }
  }

  Future<void> togglePlayPause() async {
    final session = ref.read(playbackControllerProvider);
    final bridge = ref.read(youtubeIframeBridgeProvider.notifier);
    if (session.backend == PlaybackBackend.youtubeIframe &&
        session.media?.youtubeVideoId != null) {
      if (session.state == PlaybackState.playing ||
          session.state == PlaybackState.buffering) {
        bridge.pause();
      } else {
        bridge.play();
      }
      return;
    }
    await ref.read(playbackControllerProvider.notifier).togglePlayPause();
  }

  void clear() {
    _resolveGeneration++;
    state = PlayerQueue.empty;
    ref.read(youtubeIframeBridgeProvider.notifier).stopAndClear();
    ref.read(nowPlayingStubProvider.notifier).clear();
  }

  void _applyCurrentToChromeAndIframe(Track track) {
    _setChrome(
      title: track.title,
      artist: track.artist,
      coverUrl: track.thumbnailUrl,
      sourceId: track.videoId,
      videoId: track.videoId,
      loading: false,
    );
    ref.read(youtubeIframeBridgeProvider.notifier).loadTrack(track);
  }

  void _setChrome({
    required String title,
    required String artist,
    String? coverUrl,
    String? sourceId,
    String? videoId,
    required bool loading,
  }) {
    ref.read(nowPlayingStubProvider.notifier).select(
          NowPlayingStub(
            title: title,
            artist: artist,
            coverUrl: coverUrl,
            sourceId: sourceId,
            youtubeVideoId: videoId,
          ),
        );
    final media = MediaItem(
      id: sourceId ?? '${title}_$artist',
      title: title,
      artist: artist,
      artworkUrl: coverUrl,
      providerId: 'player_queue',
      youtubeVideoId: videoId,
      preferredBackend: PlaybackBackend.youtubeIframe,
    );
    final playback = ref.read(playbackControllerProvider.notifier);
    playback.select(media);
    if (loading) {
      playback.reportExternalState(PlaybackState.loading);
    }
  }
}

final playerQueueControllerProvider =
    NotifierProvider<PlayerQueueController, PlayerQueue>(
  PlayerQueueController.new,
);

/// Shuffle upcoming / next picks (full player bottom control).
final playerShuffleProvider =
    NotifierProvider<PlayerShuffleNotifier, bool>(PlayerShuffleNotifier.new);

class PlayerShuffleNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void setEnabled(bool value) => state = value;
}
