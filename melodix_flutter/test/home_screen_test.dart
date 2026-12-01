import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/features/auth/auth_controller.dart';
import 'package:melodix/features/auth/auth_status.dart';
import 'package:melodix/features/auth/guest_store.dart';
import 'package:melodix/features/home/home_screen.dart';
import 'package:melodix/features/music/home_catalog.dart';
import 'package:melodix/features/music/models/deezer_models.dart';
import 'package:melodix/features/music/models/track.dart';
import 'package:melodix/features/music/music_providers.dart';
import 'package:melodix/features/music/resolve_playback.dart';
import 'package:melodix/features/shell/now_playing_stub.dart';
import 'package:melodix/theme/melodix_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeResolveOk extends ResolvePlaybackService {
  @override
  Future<ResolvePlaybackResult> resolveTrackByTitleArtist(
    CatalogPlayItem item,
  ) async {
    return ResolvePlaybackOk(
      Track(
        videoId: 'fake_${item.title.hashCode}',
        title: item.title,
        artist: item.artist,
        thumbnailUrl: item.coverUrl,
      ),
    );
  }

  @override
  Future<List<Track>> resolveCatalogQueue(
    List<CatalogPlayItem> items, {
    int max = 12,
  }) async =>
      const [];
}

HomeCatalog _fakeCatalog() {
  const album = DeezerAlbumHit(
    id: 'a1',
    title: 'Album Hero',
    artist: 'Quevedo',
    coverUrl: '',
    releaseDate: '2025-01-01',
    recordType: 'album',
  );
  const track = DeezerChartTrack(
    id: 't1',
    title: 'Pista Urbana',
    artist: 'Saiko',
    coverUrl: '',
    rank: 10,
  );
  final top50 = List<DeezerChartTrack>.generate(
    8,
    (i) => DeezerChartTrack(
      id: 'top_$i',
      title: i == 0 ? 'Pista Urbana' : 'Top pista $i',
      artist: 'Saiko',
      coverUrl: '',
      rank: 100 - i,
    ),
  );
  const artist = DeezerArtistHit(
    id: 'ar1',
    name: 'Feid',
    imageUrl: '',
  );
  return HomeCatalog(
    forYouReleases: const [album],
    urbanAlbums: const [album],
    urbanTracks: const [track],
    topTracks: const [track],
    top50Tracks: top50,
    artists: const [artist],
    heroAlbum: album,
    loadedAt: 1,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home shows urban sections from catalog', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeCatalogProvider.overrideWith((ref) async => _fakeCatalog()),
        ],
        child: MaterialApp(
          theme: buildMelodixTheme(),
          home: const Scaffold(
            body: HomeScreen(),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(const ValueKey('home_screen')), findsOneWidget);
    expect(find.text('Melodix'), findsOneWidget);
    expect(find.text('DESTACADO'), findsOneWidget);
    expect(find.text('Album Hero'), findsWidgets);
    expect(find.text('Para ti · urbano'), findsOneWidget);
    expect(find.text('Novedades'), findsOneWidget);
    expect(find.text('Álbumes, singles y EPs del panorama'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Artistas en tendencia'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Artistas en tendencia'), findsOneWidget);
    expect(find.text('Feid'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Top urbano'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Top urbano'), findsOneWidget);
    expect(find.text('Pista Urbana'), findsWidgets);
    expect(find.text('Top pista 5'), findsNothing);
    expect(find.textContaining('Ver el resto'), findsOneWidget);

    await tester.tap(find.textContaining('Ver el resto'));
    await tester.pumpAndSettle();
    expect(find.text('Top pista 5'), findsOneWidget);
    expect(find.text('Mostrar menos'), findsOneWidget);
  });

  testWidgets('Tapping a release resolves and updates now-playing', (tester) async {
    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeCatalogProvider.overrideWith((ref) async => _fakeCatalog()),
          resolvePlaybackServiceProvider.overrideWithValue(_FakeResolveOk()),
        ],
        child: Builder(
          builder: (context) {
            container = ProviderScope.containerOf(context);
            return MaterialApp(
              theme: buildMelodixTheme(),
              home: const Scaffold(
                body: HomeScreen(),
              ),
            );
          },
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // Hero / Para ti still show Album Hero near the top.
    await tester.tap(find.text('Album Hero').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final stub = container.read(nowPlayingStubProvider);
    expect(stub, isNotNull);
    expect(stub!.title, 'Album Hero');
    expect(stub.artist, 'Quevedo');
    expect(stub.youtubeVideoId, isNotNull);
  });

  testWidgets('Guest shell still reaches Home branding', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestStoreProvider.overrideWithValue(_FakeGuestStore(true)),
          authControllerProvider.overrideWith(_GuestAuthController.new),
          homeCatalogProvider.overrideWith((ref) async => _fakeCatalog()),
        ],
        child: MaterialApp(
          theme: buildMelodixTheme(),
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Melodix'), findsOneWidget);
  });
}

class _FakeGuestStore extends GuestStore {
  _FakeGuestStore(this._guest);
  bool _guest;

  @override
  Future<bool> isGuest() async => _guest;

  @override
  Future<void> setGuest(bool value) async {
    _guest = value;
  }
}

class _GuestAuthController extends AuthController {
  @override
  AuthSession build() => AuthSession.guest;
}
