import 'library_models.dart';
import 'library_result.dart';

/// Favorites + playlists persistence (Supabase RLS or guest local).
abstract class LibraryRepository {
  Future<LibraryResult<List<FavoriteItem>>> listFavorites();

  Future<LibraryResult<bool>> isFavorite(String videoId);

  Future<LibraryResult<FavoriteItem>> addFavorite(LibraryTrackMeta meta);

  Future<LibraryResult<LibraryDone>> removeFavorite(String videoId);

  Future<LibraryResult<List<PlaylistSummary>>> listPlaylists();

  Future<LibraryResult<PlaylistSummary>> getPlaylist(String playlistId);

  Future<LibraryResult<PlaylistSummary>> createPlaylist(String name);

  Future<LibraryResult<PlaylistSummary>> renamePlaylist(
    String playlistId,
    String name,
  );

  Future<LibraryResult<LibraryDone>> deletePlaylist(String playlistId);

  Future<LibraryResult<List<PlaylistTrackItem>>> listPlaylistTracks(
    String playlistId,
  );

  Future<LibraryResult<PlaylistTrackItem>> addTrackToPlaylist(
    String playlistId,
    LibraryTrackMeta meta,
  );

  Future<LibraryResult<LibraryDone>> removeTrackFromPlaylist(String trackRowId);
}
