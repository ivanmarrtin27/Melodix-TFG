import 'library_models.dart';

enum LibraryBackendKind { cloud, local, unavailable }

class LibraryState {
  const LibraryState({
    this.favorites = const [],
    this.favoriteVideoIds = const {},
    this.playlists = const [],
    this.favoritesLoaded = false,
    this.playlistsLoaded = false,
    this.busy = false,
    this.errorMessage,
    this.backend = LibraryBackendKind.unavailable,
  });

  final List<FavoriteItem> favorites;
  final Set<String> favoriteVideoIds;
  final List<PlaylistSummary> playlists;
  final bool favoritesLoaded;
  final bool playlistsLoaded;
  final bool busy;
  final String? errorMessage;
  final LibraryBackendKind backend;

  bool get isReady =>
      backend != LibraryBackendKind.unavailable &&
      favoritesLoaded &&
      playlistsLoaded;

  bool isLiked(String videoId) => favoriteVideoIds.contains(videoId);

  LibraryState copyWith({
    List<FavoriteItem>? favorites,
    Set<String>? favoriteVideoIds,
    List<PlaylistSummary>? playlists,
    bool? favoritesLoaded,
    bool? playlistsLoaded,
    bool? busy,
    String? errorMessage,
    bool clearError = false,
    LibraryBackendKind? backend,
  }) {
    return LibraryState(
      favorites: favorites ?? this.favorites,
      favoriteVideoIds: favoriteVideoIds ?? this.favoriteVideoIds,
      playlists: playlists ?? this.playlists,
      favoritesLoaded: favoritesLoaded ?? this.favoritesLoaded,
      playlistsLoaded: playlistsLoaded ?? this.playlistsLoaded,
      busy: busy ?? this.busy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      backend: backend ?? this.backend,
    );
  }
}
