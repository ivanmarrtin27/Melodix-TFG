import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'deezer_client.dart';
import 'home_catalog.dart';
import 'resolve_playback.dart';
import 'youtube_search_service.dart';

final deezerClientProvider = Provider<DeezerClient>((ref) {
  final client = DeezerClient();
  ref.onDispose(client.close);
  return client;
});

final youtubeSearchServiceProvider = Provider<YoutubeSearchService>((ref) {
  return YoutubeSearchService();
});

final resolvePlaybackServiceProvider = Provider<ResolvePlaybackService>((ref) {
  return ResolvePlaybackService(
    searchService: ref.watch(youtubeSearchServiceProvider),
  );
});

final homeCatalogServiceProvider = Provider<HomeCatalogService>((ref) {
  return HomeCatalogService(deezer: ref.watch(deezerClientProvider));
});

/// Dev/smoke provider — loads urban catalog from Deezer (no YouTube key).
final homeCatalogProvider = FutureProvider.autoDispose<HomeCatalog>((ref) {
  return ref
      .watch(homeCatalogServiceProvider)
      .fetchHomeCatalog()
      .timeout(const Duration(seconds: 45));
});
