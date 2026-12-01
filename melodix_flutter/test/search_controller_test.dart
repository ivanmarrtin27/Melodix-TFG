import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/features/music/models/youtube_search.dart';
import 'package:melodix/features/music/music_providers.dart';
import 'package:melodix/features/music/youtube_search_service.dart';
import 'package:melodix/features/search/search_controller.dart';
import 'package:melodix/features/search/search_history_store.dart';
import 'package:melodix/features/search/search_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSearchOk extends YoutubeSearchService {
  _FakeSearchOk(this.results);

  final List<YoutubeSearchResult> results;
  int calls = 0;
  String? lastQuery;

  @override
  Future<SearchInvokeResult> search(
    String query, {
    int maxResults = searchMaxResults,
  }) async {
    calls++;
    lastQuery = query;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return SearchInvokeOk(
      YoutubeSearchSuccess(results: results, query: query),
    );
  }
}

class _FakeSearchErr extends YoutubeSearchService {
  @override
  Future<SearchInvokeResult> search(
    String query, {
    int maxResults = searchMaxResults,
  }) async {
    return const SearchInvokeErr(
      code: 'quota_exceeded',
      message: 'Cuota de YouTube agotada por hoy. Prueba más tarde.',
    );
  }
}

class _SlowSearch extends YoutubeSearchService {
  _SlowSearch();

  final List<String> completed = [];

  @override
  Future<SearchInvokeResult> search(
    String query, {
    int maxResults = searchMaxResults,
  }) async {
    await Future<void>.delayed(Duration(milliseconds: query == 'slow' ? 80 : 10));
    completed.add(query);
    return SearchInvokeOk(
      YoutubeSearchSuccess(
        results: [
          YoutubeSearchResult(
            videoId: 'v_$query',
            title: query,
            channelTitle: 'Canal',
            thumbnailUrl: 'https://example.com/$query.jpg',
          ),
        ],
        query: query,
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('submit maps results and records history', () async {
    final fake = _FakeSearchOk([
      const YoutubeSearchResult(
        videoId: 'abc',
        title: 'Tema &amp; Remix',
        channelTitle: 'Artista',
        thumbnailUrl: 'https://i.ytimg.com/vi/abc/hqdefault.jpg',
      ),
    ]);

    final container = ProviderContainer(
      overrides: [
        youtubeSearchServiceProvider.overrideWithValue(fake),
        searchHistoryStoreProvider.overrideWithValue(SearchHistoryStore()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(searchControllerProvider.notifier).submit('Tema');
    await Future<void>.delayed(const Duration(milliseconds: 40));

    final state = container.read(searchControllerProvider);
    expect(state.phase, SearchPhase.results);
    expect(state.results, hasLength(1));
    expect(state.results.first.title, 'Tema & Remix');
    expect(state.results.first.videoId, 'abc');
    expect(state.history.first, 'Tema');
    expect(fake.calls, 1);
  });

  test('error phase surfaces Spanish message', () async {
    final container = ProviderContainer(
      overrides: [
        youtubeSearchServiceProvider.overrideWithValue(_FakeSearchErr()),
        searchHistoryStoreProvider.overrideWithValue(SearchHistoryStore()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(searchControllerProvider.notifier).submit('x');
    final state = container.read(searchControllerProvider);
    expect(state.phase, SearchPhase.error);
    expect(state.errorCode, 'quota_exceeded');
    expect(state.errorMessage, contains('Cuota'));
  });

  test('stale response is ignored when query changes', () async {
    final slow = _SlowSearch();
    final container = ProviderContainer(
      overrides: [
        youtubeSearchServiceProvider.overrideWithValue(slow),
        searchHistoryStoreProvider.overrideWithValue(SearchHistoryStore()),
      ],
    );
    addTearDown(container.dispose);

    final ctrl = container.read(searchControllerProvider.notifier);
    // Start slow search, then overwrite with fast one.
    final first = ctrl.submit('slow');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await ctrl.submit('fast');
    await first;
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final state = container.read(searchControllerProvider);
    expect(state.results.single.videoId, 'v_fast');
    expect(state.query, 'fast');
  });

  test('empty query returns idle without calling service', () async {
    final fake = _FakeSearchOk(const []);
    final container = ProviderContainer(
      overrides: [
        youtubeSearchServiceProvider.overrideWithValue(fake),
        searchHistoryStoreProvider.overrideWithValue(SearchHistoryStore()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(searchControllerProvider.notifier).submit('   ');
    expect(container.read(searchControllerProvider).phase, SearchPhase.idle);
    expect(fake.calls, 0);
  });
}
