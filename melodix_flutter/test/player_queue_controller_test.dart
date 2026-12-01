import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/audio/playback_controller.dart';
import 'package:melodix/core/audio/playback_state.dart';
import 'package:melodix/features/music/models/track.dart';
import 'package:melodix/features/music/music_providers.dart';
import 'package:melodix/features/music/resolve_playback.dart';
import 'package:melodix/features/player/player_queue_controller.dart';
import 'package:melodix/features/shell/now_playing_stub.dart';

class _FakeResolve extends ResolvePlaybackService {
  _FakeResolve(this._result);

  final ResolvePlaybackResult _result;
  int calls = 0;

  @override
  Future<ResolvePlaybackResult> resolveTrackByTitleArtist(
    CatalogPlayItem item,
  ) async {
    calls++;
    return _result;
  }

  @override
  Future<List<Track>> resolveCatalogQueue(
    List<CatalogPlayItem> items, {
    int max = 12,
  }) async {
    return const [];
  }
}

void main() {
  test('playCatalogItems resolves and sets queue + chrome', () async {
    final fake = _FakeResolve(
      const ResolvePlaybackOk(
        Track(
          videoId: 'yt_demo_1',
          title: 'Pista Urbana',
          artist: 'Saiko',
          thumbnailUrl: 'https://example.com/c.jpg',
        ),
      ),
    );

    final container = ProviderContainer(
      overrides: [
        resolvePlaybackServiceProvider.overrideWithValue(fake),
      ],
    );
    addTearDown(container.dispose);

    await container.read(playerQueueControllerProvider.notifier).playCatalogItems(
      const [
        CatalogPlayItem(title: 'Pista Urbana', artist: 'Saiko'),
      ],
      startIndex: 0,
    );

    expect(fake.calls, 1);
    final queue = container.read(playerQueueControllerProvider);
    expect(queue.current?.videoId, 'yt_demo_1');
    expect(container.read(nowPlayingStubProvider)?.title, 'Pista Urbana');
    expect(
      container.read(playbackControllerProvider).media?.youtubeVideoId,
      'yt_demo_1',
    );
  });

  test('playTracks skip next/prev', () {
    final container = ProviderContainer(
      overrides: [
        resolvePlaybackServiceProvider.overrideWithValue(
          _FakeResolve(
            const ResolvePlaybackErr('unused'),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final ctrl = container.read(playerQueueControllerProvider.notifier);
    ctrl.playTracks(
      const [
        Track(videoId: '1', title: 'One', artist: 'A'),
        Track(videoId: '2', title: 'Two', artist: 'A'),
      ],
    );

    expect(container.read(playerQueueControllerProvider).current?.videoId, '1');
    ctrl.skipNext();
    expect(container.read(playerQueueControllerProvider).current?.videoId, '2');
    ctrl.skipPrevious();
    // position is 0 → goes previous
    expect(container.read(playerQueueControllerProvider).current?.videoId, '1');
  });

  test('resolve error reports PlaybackState.error', () async {
    final container = ProviderContainer(
      overrides: [
        resolvePlaybackServiceProvider.overrideWithValue(
          _FakeResolve(const ResolvePlaybackErr('No match')),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(playerQueueControllerProvider.notifier).playCatalogItems(
      const [CatalogPlayItem(title: 'X', artist: 'Y')],
      startIndex: 0,
    );

    expect(
      container.read(playbackControllerProvider).state,
      PlaybackState.error,
    );
    expect(
      container.read(playbackControllerProvider).errorMessage,
      'No match',
    );
  });
}
