import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/features/music/resolve_match.dart';

void main() {
  group('scoreSearchMatch', () {
    test('scores higher when title and artist tokens appear', () {
      const good = SearchHitView(
        title: 'Bad Bunny - Monaco (Official Video)',
        channelTitle: 'Bad Bunny',
      );
      const weak = SearchHitView(
        title: 'Despacito',
        channelTitle: 'Luis Fonsi',
      );

      final goodScore = scoreSearchMatch(good, 'Monaco', 'Bad Bunny');
      final weakScore = scoreSearchMatch(weak, 'Monaco', 'Bad Bunny');

      expect(goodScore, greaterThan(weakScore));
      expect(weakScore, lessThan(2));
    });

    test('pickBestSearchMatch returns null on weak scores', () {
      const results = [
        SearchHitView(title: 'Despacito', channelTitle: 'Luis Fonsi'),
      ];
      expect(
        pickBestSearchMatch(results, 'Monaco', 'Bad Bunny'),
        isNull,
      );
    });
  });
}
