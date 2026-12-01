import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/features/music/models/youtube_search.dart';
import 'package:melodix/features/music/music_providers.dart';
import 'package:melodix/features/music/youtube_search_service.dart';
import 'package:melodix/features/search/search_controller.dart';
import 'package:melodix/features/search/search_history_store.dart';
import 'package:melodix/features/search/search_screen.dart';
import 'package:melodix/theme/melodix_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeYt extends YoutubeSearchService {
  @override
  Future<SearchInvokeResult> search(
    String query, {
    int maxResults = searchMaxResults,
  }) async {
    return SearchInvokeOk(
      YoutubeSearchSuccess(
        results: [
          YoutubeSearchResult(
            videoId: 'vid1',
            title: 'Hit de prueba',
            channelTitle: 'Canal Melodix',
            thumbnailUrl: 'https://i.ytimg.com/vi/vid1/hqdefault.jpg',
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

  testWidgets('Search idle copy and results after submit', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          youtubeSearchServiceProvider.overrideWithValue(_FakeYt()),
          searchHistoryStoreProvider.overrideWithValue(SearchHistoryStore()),
        ],
        child: MaterialApp(
          theme: buildMelodixTheme(),
          home: const SearchScreen(),
        ),
      ),
    );

    await tester.pump();
    expect(find.byKey(const ValueKey('search_screen')), findsOneWidget);
    expect(find.text('Busca tu música'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('search_field')), 'hit');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const ValueKey('search_results_list')), findsOneWidget);
    expect(find.text('Hit de prueba'), findsOneWidget);
    expect(find.text('Canal Melodix'), findsOneWidget);
  });
}
