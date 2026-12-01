import '../music/models/track.dart';

enum SearchPhase {
  /// Empty query — show history / idle copy.
  idle,

  /// Debounce pending or Edge Function in flight.
  loading,

  /// Non-empty results from YouTube EF.
  results,

  /// EF OK but zero hits.
  empty,

  /// Network / auth / quota / misconfig.
  error,
}

/// Immutable UI state for F6 Buscar.
class SearchState {
  const SearchState({
    this.query = '',
    this.phase = SearchPhase.idle,
    this.results = const [],
    this.errorMessage,
    this.errorCode,
    this.history = const [],
  });

  final String query;
  final SearchPhase phase;
  final List<Track> results;
  final String? errorMessage;
  final String? errorCode;
  final List<String> history;

  bool get hasQuery => query.trim().isNotEmpty;

  SearchState copyWith({
    String? query,
    SearchPhase? phase,
    List<Track>? results,
    String? errorMessage,
    String? errorCode,
    List<String>? history,
    bool clearError = false,
  }) {
    return SearchState(
      query: query ?? this.query,
      phase: phase ?? this.phase,
      results: results ?? this.results,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      history: history ?? this.history,
    );
  }
}
