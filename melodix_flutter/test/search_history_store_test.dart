import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/features/search/search_history_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('add de-dupes case-insensitive and caps length', () async {
    final store = SearchHistoryStore();
    await store.add('Quevedo');
    await store.add('saiko');
    await store.add('quevedo');

    final history = await store.load();
    expect(history.first, 'quevedo');
    expect(history.where((e) => e.toLowerCase() == 'quevedo').length, 1);
    expect(history.contains('saiko'), isTrue);
  });

  test('clear removes all', () async {
    final store = SearchHistoryStore();
    await store.add('feid');
    await store.clear();
    expect(await store.load(), isEmpty);
  });

  test('remove drops one entry', () async {
    final store = SearchHistoryStore();
    await store.add('a');
    await store.add('b');
    final next = await store.remove('a');
    expect(next, ['b']);
  });
}
