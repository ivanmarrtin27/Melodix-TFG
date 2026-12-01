import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/features/library/library_models.dart';
import 'package:melodix/features/library/library_result.dart';
import 'package:melodix/features/library/local_library_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const meta = LibraryTrackMeta(
    videoId: 'abc123',
    title: 'Titulo',
    channelTitle: 'Artista',
    thumbnailUrl: 'https://example.com/t.jpg',
  );

  test('favorites add / toggle / list', () async {
    final store = LocalLibraryStore();
    expect((await store.listFavorites()).dataOrNull, isEmpty);

    final add = await store.addFavorite(meta);
    expect(add, isA<LibraryOk<FavoriteItem>>());
    expect((await store.isFavorite('abc123')).dataOrNull, isTrue);

    final list = (await store.listFavorites()).dataOrNull!;
    expect(list, hasLength(1));
    expect(list.first.title, 'Titulo');

    await store.removeFavorite('abc123');
    expect((await store.isFavorite('abc123')).dataOrNull, isFalse);
  });

  test('playlist create add remove', () async {
    final store = LocalLibraryStore();
    final created = await store.createPlaylist('  Mi lista  ');
    expect(created, isA<LibraryOk<PlaylistSummary>>());
    final id = created.dataOrNull!.id;
    expect(created.dataOrNull!.name, 'Mi lista');

    final add = await store.addTrackToPlaylist(id, meta);
    expect(add, isA<LibraryOk<PlaylistTrackItem>>());

    final dup = await store.addTrackToPlaylist(id, meta);
    expect(dup, isA<LibraryErr<PlaylistTrackItem>>());

    final tracks = (await store.listPlaylistTracks(id)).dataOrNull!;
    expect(tracks, hasLength(1));

    await store.removeTrackFromPlaylist(tracks.first.id);
    expect((await store.listPlaylistTracks(id)).dataOrNull, isEmpty);

    await store.renamePlaylist(id, 'Nueva');
    expect((await store.getPlaylist(id)).dataOrNull!.name, 'Nueva');

    await store.deletePlaylist(id);
    expect((await store.listPlaylists()).dataOrNull, isEmpty);
  });

  test('blank playlist name rejected', () async {
    final store = LocalLibraryStore();
    final res = await store.createPlaylist('   ');
    expect(res, isA<LibraryErr<PlaylistSummary>>());
  });

  test('LibraryTrackMeta maps to Track', () {
    final track = meta.toTrack();
    expect(track.videoId, 'abc123');
    expect(track.artist, 'Artista');
    expect(LibraryTrackMeta.fromTrack(track).channelTitle, 'Artista');
  });
}
