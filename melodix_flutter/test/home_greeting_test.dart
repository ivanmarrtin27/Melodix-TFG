import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/features/home/home_greeting.dart';

void main() {
  group('homeGreetingForHour', () {
    test('mornings', () {
      expect(homeGreetingForHour(5), 'Buenos días');
      expect(homeGreetingForHour(11), 'Buenos días');
    });

    test('afternoons', () {
      expect(homeGreetingForHour(12), 'Buenas tardes');
      expect(homeGreetingForHour(19), 'Buenas tardes');
    });

    test('nights', () {
      expect(homeGreetingForHour(20), 'Buenas noches');
      expect(homeGreetingForHour(0), 'Buenas noches');
      expect(homeGreetingForHour(4), 'Buenas noches');
    });
  });

  test('homeGreetingNow uses local hour', () {
    expect(
      homeGreetingNow(DateTime(2026, 11, 28, 9)),
      'Buenos días',
    );
  });
}
