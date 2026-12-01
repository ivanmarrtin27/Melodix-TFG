import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/music/music_providers.dart';
import 'adapters/deezer_media_adapter.dart';
import 'adapters/local_file_media_stub.dart';
import 'adapters/youtube_search_adapter.dart';
import 'media_provider.dart';

final deezerMediaAdapterProvider = Provider<DeezerMediaAdapter>((ref) {
  return DeezerMediaAdapter(ref.watch(deezerClientProvider));
});

final youtubeSearchAdapterProvider = Provider<YoutubeSearchAdapter>((ref) {
  return YoutubeSearchAdapter(ref.watch(youtubeSearchServiceProvider));
});

final localFileMediaStubProvider = Provider<LocalFileMediaStub>((ref) {
  return const LocalFileMediaStub();
});

/// Registered media sources for future picker / settings UI.
final mediaProvidersProvider = Provider<List<MediaProvider>>((ref) {
  return [
    ref.watch(deezerMediaAdapterProvider),
    ref.watch(youtubeSearchAdapterProvider),
    ref.watch(localFileMediaStubProvider),
  ];
});
