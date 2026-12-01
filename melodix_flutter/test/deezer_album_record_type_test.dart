import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/features/music/models/deezer_models.dart';

void main() {
  test('recordTypeLabel maps Deezer types to Spanish UI labels', () {
    expect(
      const DeezerAlbumHit(
        id: '1',
        title: 'A',
        artist: 'B',
        coverUrl: 'x',
        recordType: 'album',
      ).recordTypeLabel,
      'Álbum',
    );
    expect(
      const DeezerAlbumHit(
        id: '2',
        title: 'S',
        artist: 'B',
        coverUrl: 'x',
        recordType: 'single',
      ).recordTypeLabel,
      'Single',
    );
    expect(
      const DeezerAlbumHit(
        id: '3',
        title: 'E',
        artist: 'B',
        coverUrl: 'x',
        recordType: 'ep',
      ).recordTypeLabel,
      'EP',
    );
    expect(
      const DeezerAlbumHit(
        id: '4',
        title: 'X',
        artist: 'B',
        coverUrl: 'x',
      ).recordTypeLabel,
      'Lanzamiento',
    );
  });
}
