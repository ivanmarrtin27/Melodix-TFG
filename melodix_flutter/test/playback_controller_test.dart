import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/audio/playback_backend.dart';
import 'package:melodix/core/audio/playback_controller.dart';
import 'package:melodix/core/audio/playback_state.dart';
import 'package:melodix/core/media/media_item.dart';

void main() {
  test('select without videoId → Loading; with videoId → Ready', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final ctrl = container.read(playbackControllerProvider.notifier);
    expect(container.read(playbackControllerProvider).state, PlaybackState.idle);

    ctrl.select(
      const MediaItem(
        id: '1',
        title: 'Track',
        artist: 'Artist',
        preferredBackend: PlaybackBackend.youtubeIframe,
      ),
    );

    var session = container.read(playbackControllerProvider);
    expect(session.state, PlaybackState.loading);
    expect(session.media?.title, 'Track');
    expect(session.backend, PlaybackBackend.youtubeIframe);

    ctrl.select(
      const MediaItem(
        id: '1',
        title: 'Track',
        artist: 'Artist',
        youtubeVideoId: 'abc',
        preferredBackend: PlaybackBackend.youtubeIframe,
      ),
    );
    session = container.read(playbackControllerProvider);
    expect(session.state, PlaybackState.ready);
  });

  test('play/pause toggles optimistic IFrame session states', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final ctrl = container.read(playbackControllerProvider.notifier);
    ctrl.select(
      const MediaItem(
        id: 'yt1',
        title: 'Song',
        artist: 'Band',
        youtubeVideoId: 'abc123',
        preferredBackend: PlaybackBackend.youtubeIframe,
      ),
    );

    await ctrl.play();
    expect(
      container.read(playbackControllerProvider).state,
      PlaybackState.playing,
    );

    await ctrl.pause();
    expect(
      container.read(playbackControllerProvider).state,
      PlaybackState.paused,
    );
  });

  test('clear returns to idle', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final ctrl = container.read(playbackControllerProvider.notifier);
    ctrl.select(
      const MediaItem(
        id: 'x',
        title: 'T',
        artist: 'A',
        preferredBackend: PlaybackBackend.youtubeIframe,
      ),
    );
    ctrl.clear();
    expect(container.read(playbackControllerProvider).state, PlaybackState.idle);
    expect(container.read(playbackControllerProvider).media, isNull);
  });
}
