import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/features/music/models/track.dart';
import 'package:melodix/features/player/player_queue.dart';

void main() {
  const a = Track(videoId: 'aaa', title: 'A', artist: 'Art');
  const b = Track(videoId: 'bbb', title: 'B', artist: 'Art');
  const c = Track(videoId: 'ccc', title: 'C', artist: 'Art');

  group('PlayerQueueLogic', () {
    test('next/previous indices', () {
      expect(PlayerQueueLogic.nextIndex(0, 3), 1);
      expect(PlayerQueueLogic.nextIndex(2, 3), isNull);
      expect(PlayerQueueLogic.previousIndex(2, 3), 1);
      expect(PlayerQueueLogic.previousIndex(0, 3), isNull);
      expect(PlayerQueueLogic.nextIndex(0, 0), isNull);
    });

    test('prefetchVideoId is next track id', () {
      expect(
        PlayerQueueLogic.prefetchVideoId(const [a, b, c], 0),
        'bbb',
      );
      expect(
        PlayerQueueLogic.prefetchVideoId(const [a, b, c], 2),
        isNull,
      );
      expect(PlayerQueueLogic.hasPrefetch(const [a, b], 0), isTrue);
      expect(PlayerQueueLogic.hasPrefetch(const [a], 0), isFalse);
    });

    test('clampIndex', () {
      expect(PlayerQueueLogic.clampIndex(-1, 3), 0);
      expect(PlayerQueueLogic.clampIndex(9, 3), 2);
      expect(PlayerQueueLogic.clampIndex(1, 0), isNull);
    });
  });

  group('PlayerQueue', () {
    test('fromTracks + advance/retreat', () {
      var q = PlayerQueue.fromTracks(const [a, b, c], startIndex: 1);
      expect(q.current?.videoId, 'bbb');
      expect(q.prefetchVideoId, 'ccc');
      expect(q.canGoNext, isTrue);
      expect(q.canGoPrevious, isTrue);

      q = q.advance();
      expect(q.current?.videoId, 'ccc');
      expect(q.canGoNext, isFalse);
      expect(q.prefetchVideoId, isNull);

      q = q.retreat();
      expect(q.current?.videoId, 'bbb');
    });

    test('empty queue', () {
      expect(PlayerQueue.empty.isEmpty, isTrue);
      expect(PlayerQueue.empty.current, isNull);
      expect(PlayerQueue.empty.canGoNext, isFalse);
    });
  });
}
