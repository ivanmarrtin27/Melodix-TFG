import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player/youtube_player.dart';

import '../../core/audio/playback_controller.dart';
import '../../core/audio/playback_state.dart';
import '../music/models/track.dart';
import 'player_queue_controller.dart';

export '../music/models/track.dart' show PlayerVisualMode;

/// Owns the single official YouTube IFrame [YoutubePlayerController].
///
/// Kept alive at shell level so tab navigation does not dispose the session.
/// Only one [YoutubePlayer] widget should mount this controller at a time
/// (mini XOR full — see [playerUiOpenProvider]).
///
/// **Web:** browsers often block unmuted autoplay after async resolve
/// (Home tap → network → `playVideo`). The video still loads; user taps ▶.
/// YouTube controls stay visible on web as a fallback play surface.
class YoutubeIframeBridge extends Notifier<YoutubePlayerController?> {
  StreamSubscription<YoutubePlayerValue>? _valueSub;
  StreamSubscription<YoutubeVideoState>? _videoStateSub;
  YoutubePlayerController? _controller;
  String? _loadedVideoId;
  bool _endingHandled = false;
  bool _autoplayHintShown = false;

  static const _webAutoplayHint =
      'Toca ▶ para reproducir (el navegador bloqueó el autoplay).';

  @override
  YoutubePlayerController? build() {
    ref.onDispose(_tearDown);
    return _controller;
  }

  /// Dispose without touching [state] (Riverpod forbids state writes in onDispose).
  void _tearDown() {
    _valueSub?.cancel();
    _videoStateSub?.cancel();
    _valueSub = null;
    _videoStateSub = null;
    _controller?.close();
    _controller = null;
    _loadedVideoId = null;
    _autoplayHintShown = false;
  }

  YoutubePlayerParams get _params => YoutubePlayerParams(
        // Web: keep YT controls so the user can tap play inside the iframe
        // when the browser blocks scripted unmuted autoplay.
        showControls: kIsWeb,
        showFullscreenButton: false,
        mute: false,
        loop: false,
        enableCaption: false,
        pointerEvents: PointerEvents.auto,
        // Native hosts need appId for Referer/origin (error 153).
        // Web uses page origin from the HTML host — do not override.
        appId: kIsWeb ? null : 'com.melodix.app.melodix',
      );

  YoutubePlayerController _ensureController({required String videoId}) {
    final existing = _controller;
    if (existing != null) {
      if (_loadedVideoId != videoId) {
        existing.loadVideoById(videoId: videoId);
        _loadedVideoId = videoId;
        _endingHandled = false;
        _autoplayHintShown = false;
      }
      return existing;
    }

    final controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: true,
      params: _params,
    );
    _controller = controller;
    _loadedVideoId = videoId;
    _endingHandled = false;
    _autoplayHintShown = false;
    _attachListeners(controller);
    state = controller;
    return controller;
  }

  void _attachListeners(YoutubePlayerController controller) {
    _valueSub?.cancel();
    _videoStateSub?.cancel();

    _valueSub = controller.stream.listen((value) {
      if (!ref.mounted) return;
      final playback = ref.read(playbackControllerProvider.notifier);

      if (value.hasError) {
        playback.reportExternalState(
          PlaybackState.error,
          errorMessage: 'No se pudo reproducir este vídeo en YouTube.',
        );
        return;
      }

      if (value.isAutoplayBlocked) {
        _autoplayHintShown = true;
        playback.reportExternalState(
          PlaybackState.paused,
          errorMessage: _webAutoplayHint,
        );
        return;
      }

      if (!value.isReady) {
        playback.reportExternalState(PlaybackState.loading);
        return;
      }

      switch (value.playerState) {
        case PlayerState.playing:
          _endingHandled = false;
          _autoplayHintShown = false;
          playback.reportExternalState(PlaybackState.playing);
        case PlayerState.paused:
          playback.reportExternalState(
            PlaybackState.paused,
            errorMessage: _autoplayHintShown ? _webAutoplayHint : null,
          );
        case PlayerState.buffering:
          playback.reportExternalState(PlaybackState.buffering);
        case PlayerState.ended:
          playback.reportExternalState(PlaybackState.completed);
          if (!_endingHandled) {
            _endingHandled = true;
            unawaited(
              ref.read(playerQueueControllerProvider.notifier).skipNext(),
            );
          }
        case PlayerState.unknown:
        case PlayerState.unStarted:
        case PlayerState.cued:
          playback.reportExternalState(PlaybackState.ready);
      }
    });

    _videoStateSub = controller.videoStateStream.listen((videoState) {
      if (!ref.mounted) return;
      final seconds = controller.duration;
      ref.read(playbackControllerProvider.notifier).reportProgress(
            position: videoState.position,
            duration: Duration(
              milliseconds: (seconds * 1000).round().clamp(0, 1 << 31),
            ),
          );
    });
  }

  /// Load / replace the current video and start playback via IFrame.
  void loadTrack(Track track, {bool autoPlay = true}) {
    final id = track.videoId.trim();
    if (id.isEmpty) return;

    final controller = _ensureController(videoId: id);
    if (autoPlay) {
      controller.playVideo();
    } else {
      controller.pauseVideo();
    }
    // On web, do not claim "playing" until the IFrame reports it —
    // unmuted autoplay is often blocked after the async resolve.
    ref.read(playbackControllerProvider.notifier).reportExternalState(
          autoPlay && !kIsWeb
              ? PlaybackState.playing
              : PlaybackState.ready,
        );
  }

  void play() {
    _autoplayHintShown = false;
    _controller?.playVideo();
    ref
        .read(playbackControllerProvider.notifier)
        .reportExternalState(PlaybackState.playing);
  }

  void pause() {
    _controller?.pauseVideo();
    ref
        .read(playbackControllerProvider.notifier)
        .reportExternalState(PlaybackState.paused);
  }

  void seekTo(Duration position) {
    _controller?.seekTo(
      seconds: position.inMilliseconds / 1000,
      allowSeekAhead: true,
    );
  }

  void stopAndClear() {
    _controller?.stopVideo();
    _tearDown();
    state = null;
  }
}

final youtubeIframeBridgeProvider =
    NotifierProvider<YoutubeIframeBridge, YoutubePlayerController?>(
  YoutubeIframeBridge.new,
);

/// Whether the full player sheet is open (hides mini embed to keep one IFrame).
final playerUiOpenProvider = NotifierProvider<PlayerUiOpenNotifier, bool>(
  PlayerUiOpenNotifier.new,
);

class PlayerUiOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void open() => state = true;
  void close() => state = false;
  void toggle() => state = !state;
}

/// Cover-first vs video-first layout in the full player.
final playerVisualModeProvider =
    NotifierProvider<PlayerVisualModeNotifier, PlayerVisualMode>(
  PlayerVisualModeNotifier.new,
);

class PlayerVisualModeNotifier extends Notifier<PlayerVisualMode> {
  @override
  PlayerVisualMode build() => PlayerVisualMode.cover;

  void setMode(PlayerVisualMode mode) => state = mode;

  void toggle() {
    state = state == PlayerVisualMode.cover
        ? PlayerVisualMode.video
        : PlayerVisualMode.cover;
  }
}
