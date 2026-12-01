import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../music/models/track.dart';
import '../music/music_providers.dart';
import '../music/youtube_search_service.dart';
import 'search_history_store.dart';
import 'search_state.dart';

final searchHistoryStoreProvider = Provider<SearchHistoryStore>((ref) {
  return SearchHistoryStore();
});

final searchControllerProvider =
    NotifierProvider<SearchController, SearchState>(SearchController.new);

/// Debounced YouTube search via Edge Function + local history.
///
/// Stale responses are dropped with a generation counter (no YouTube scrape).
class SearchController extends Notifier<SearchState> {
  Timer? _debounce;
  int _generation = 0;

  @override
  SearchState build() {
    ref.onDispose(() {
      _debounce?.cancel();
      _generation++;
    });
    // Fire-and-forget history hydrate.
    Future.microtask(_hydrateHistory);
    return const SearchState();
  }

  Future<void> _hydrateHistory() async {
    final history = await ref.read(searchHistoryStoreProvider).load();
    if (!ref.mounted) return;
    state = state.copyWith(history: history);
  }

  /// Called on every TextField change (keeps raw [text] for the field).
  void onQueryChanged(String text) {
    state = state.copyWith(query: text, clearError: true);
    _debounce?.cancel();

    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      _generation++;
      state = state.copyWith(
        phase: SearchPhase.idle,
        results: const [],
        clearError: true,
      );
      return;
    }

    state = state.copyWith(phase: SearchPhase.loading, results: const []);
    _debounce = Timer(
      const Duration(milliseconds: searchDebounceMs),
      () => unawaited(_runSearch(trimmed)),
    );
  }

  /// Immediate search (history chip / submit on keyboard).
  Future<void> submit(String text) async {
    _debounce?.cancel();
    final trimmed = text.trim();
    state = state.copyWith(query: trimmed, clearError: true);
    if (trimmed.isEmpty) {
      _generation++;
      state = state.copyWith(
        phase: SearchPhase.idle,
        results: const [],
        clearError: true,
      );
      return;
    }
    state = state.copyWith(phase: SearchPhase.loading, results: const []);
    await _runSearch(trimmed);
  }

  void clearQuery() {
    _debounce?.cancel();
    _generation++;
    state = state.copyWith(
      query: '',
      phase: SearchPhase.idle,
      results: const [],
      clearError: true,
    );
  }

  Future<void> retry() async {
    final q = state.query.trim();
    if (q.isEmpty) return;
    _debounce?.cancel();
    state = state.copyWith(phase: SearchPhase.loading, clearError: true);
    await _runSearch(q);
  }

  Future<void> clearHistory() async {
    await ref.read(searchHistoryStoreProvider).clear();
    if (!ref.mounted) return;
    state = state.copyWith(history: const []);
  }

  Future<void> removeHistoryItem(String query) async {
    final next = await ref.read(searchHistoryStoreProvider).remove(query);
    if (!ref.mounted) return;
    state = state.copyWith(history: next);
  }

  Future<void> _runSearch(String query) async {
    final gen = ++_generation;
    final service = ref.read(youtubeSearchServiceProvider);
    final result = await service.search(query);
    if (gen != _generation || !ref.mounted) return;

    switch (result) {
      case SearchInvokeOk(:final data):
        final tracks = mapSearchResultsToTracks(
          data.results.where((r) => r.videoId.trim().isNotEmpty).toList(),
        );
        final enriched = await _maybeEnrichCovers(tracks, generation: gen);
        if (gen != _generation || !ref.mounted) return;

        final history =
            await ref.read(searchHistoryStoreProvider).add(query);
        if (gen != _generation || !ref.mounted) return;

        state = state.copyWith(
          phase: enriched.isEmpty ? SearchPhase.empty : SearchPhase.results,
          results: enriched,
          history: history,
          clearError: true,
        );
      case SearchInvokeErr(:final code, :final message):
        state = state.copyWith(
          phase: SearchPhase.error,
          results: const [],
          errorCode: code,
          errorMessage: message,
        );
    }
  }

  /// Best-effort Deezer covers when YouTube thumbnail is missing (optional).
  Future<List<Track>> _maybeEnrichCovers(
    List<Track> tracks, {
    required int generation,
  }) async {
    if (tracks.isEmpty) return tracks;
    final need = tracks
        .where((t) => (t.thumbnailUrl ?? '').trim().isEmpty)
        .take(5)
        .toList(growable: false);
    if (need.isEmpty) return tracks;

    final deezer = ref.read(deezerClientProvider);
    final covers = <String, String>{};
    for (final t in need) {
      if (generation != _generation || !ref.mounted) return tracks;
      try {
        final hit = await deezer.searchDeezerTrack('${t.title} ${t.artist}');
        final url = hit?.coverUrl.trim();
        if (url != null && url.isNotEmpty) {
          covers[t.videoId] = url;
        }
      } catch (_) {
        // Cover enrich is optional — ignore Deezer failures.
      }
    }
    if (covers.isEmpty) return tracks;
    return tracks
        .map(
          (t) => covers.containsKey(t.videoId)
              ? t.copyWith(thumbnailUrl: covers[t.videoId])
              : t,
        )
        .toList(growable: false);
  }
}
