import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../media/media_item.dart';
import 'local_audio_engine.dart';
import 'playback_backend.dart';
import 'playback_session.dart';
import 'playback_state.dart';

/// Central playback state machine.
///
/// Path A (IFrame): UI / [YoutubeIframeBridge] drive real audio and call
/// [reportExternalState] / [reportProgress]. Path B uses [LocalAudioEngine].
class PlaybackController extends Notifier<PlaybackSession> {
  LocalAudioEngine? _local;

  @override
  PlaybackSession build() {
    ref.onDispose(() {
      _local?.dispose();
      _local = null;
    });
    return PlaybackSession.idle;
  }

  /// Select media for chrome (mini-player). Prefer attaching a videoId before play.
  void select(MediaItem item, {PlaybackBackend? backend}) {
    var resolvedBackend = backend ?? item.preferredBackend;
    if (resolvedBackend == PlaybackBackend.none &&
        item.youtubeVideoId != null) {
      resolvedBackend = PlaybackBackend.youtubeIframe;
    }
    final nextState = resolvedBackend == PlaybackBackend.localAudio &&
            item.localUri != null
        ? PlaybackState.loading
        : (item.youtubeVideoId == null || item.youtubeVideoId!.isEmpty)
            ? PlaybackState.loading
            : PlaybackState.ready;

    state = PlaybackSession(
      state: nextState,
      media: item,
      backend: resolvedBackend,
    );

    if (state.backend == PlaybackBackend.localAudio && item.localUri != null) {
      _loadLocal(item.localUri!);
    }
  }

  Future<void> _loadLocal(String uriString) async {
    try {
      _local ??= LocalAudioEngine();
      final uri = Uri.parse(uriString);
      await _local!.loadAuthorizedUri(uri);
      if (!ref.mounted) return;
      state = state.copyWith(state: PlaybackState.ready, clearError: true);
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        state: PlaybackState.error,
        errorMessage: 'No se pudo cargar el audio local.',
      );
    }
  }

  /// Optimistic play for IFrame path; local uses just_audio when loaded.
  Future<void> play() async {
    if (!state.hasMedia) return;

    if (state.backend == PlaybackBackend.localAudio) {
      try {
        state = state.copyWith(state: PlaybackState.loading, clearError: true);
        await _local?.play();
        if (!ref.mounted) return;
        state = state.copyWith(state: PlaybackState.playing);
      } catch (_) {
        if (!ref.mounted) return;
        state = state.copyWith(
          state: PlaybackState.error,
          errorMessage: 'Error al reproducir archivo local.',
        );
      }
      return;
    }

    if (state.state == PlaybackState.ready ||
        state.state == PlaybackState.paused ||
        state.state == PlaybackState.completed ||
        state.state == PlaybackState.loading) {
      state = state.copyWith(state: PlaybackState.playing);
    }
  }

  Future<void> pause() async {
    if (state.backend == PlaybackBackend.localAudio) {
      await _local?.pause();
    }
    if (!ref.mounted) return;
    if (state.state == PlaybackState.playing ||
        state.state == PlaybackState.buffering) {
      state = state.copyWith(state: PlaybackState.paused);
    }
  }

  Future<void> togglePlayPause() async {
    if (state.state == PlaybackState.playing ||
        state.state == PlaybackState.buffering) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> stop() async {
    if (state.backend == PlaybackBackend.localAudio) {
      await _local?.stop();
    }
    if (!ref.mounted) return;
    state = state.copyWith(
      state: PlaybackState.idle,
      clearMedia: true,
      position: Duration.zero,
      duration: Duration.zero,
    );
  }

  void clear() {
    state = PlaybackSession.idle;
  }

  /// Called by IFrame host when buffer / play / end events arrive.
  void reportExternalState(PlaybackState next, {String? errorMessage}) {
    state = state.copyWith(
      state: next,
      errorMessage: errorMessage,
      clearError: errorMessage == null,
      backend: PlaybackBackend.youtubeIframe,
    );
  }

  /// Progress from IFrame `videoStateStream` (seconds → Duration).
  void reportProgress({
    required Duration position,
    required Duration duration,
  }) {
    if (!state.hasMedia) return;
    state = state.copyWith(position: position, duration: duration);
  }
}

final playbackControllerProvider =
    NotifierProvider<PlaybackController, PlaybackSession>(
  PlaybackController.new,
);
