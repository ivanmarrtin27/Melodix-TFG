import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/supabase_bootstrap.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_status.dart';
import '../music/models/track.dart';
import 'library_models.dart';
import 'library_repository.dart';
import 'library_result.dart';
import 'library_state.dart';
import 'local_library_store.dart';
import 'supabase_library_repository.dart';

final localLibraryStoreProvider = Provider<LocalLibraryStore>((ref) {
  return LocalLibraryStore();
});

/// Resolves cloud (authenticated + Supabase) vs guest local store.
final libraryRepositoryProvider = Provider<LibraryRepository?>((ref) {
  final session = ref.watch(authControllerProvider);
  if (session.status == AuthStatus.authenticated &&
      session.user != null &&
      melodixSupabaseReady) {
    return SupabaseLibraryRepository(userId: session.user!.id);
  }
  if (session.status == AuthStatus.guest) {
    return ref.watch(localLibraryStoreProvider);
  }
  // Authenticated without Supabase ready → fall back to local so UX works.
  if (session.status == AuthStatus.authenticated) {
    return ref.watch(localLibraryStoreProvider);
  }
  return null;
});

final libraryControllerProvider =
    NotifierProvider<LibraryController, LibraryState>(LibraryController.new);

class LibraryController extends Notifier<LibraryState> {
  int _gen = 0;

  LibraryRepository? get _repo => ref.read(libraryRepositoryProvider);

  @override
  LibraryState build() {
    ref.listen<AuthSession>(authControllerProvider, (prev, next) {
      if (prev?.status != next.status || prev?.user?.id != next.user?.id) {
        Future.microtask(refreshAll);
      }
    });
    Future.microtask(refreshAll);
    return const LibraryState();
  }

  LibraryBackendKind _backendKind() {
    final session = ref.read(authControllerProvider);
    if (session.status == AuthStatus.authenticated && melodixSupabaseReady) {
      return LibraryBackendKind.cloud;
    }
    if (session.status == AuthStatus.guest ||
        session.status == AuthStatus.authenticated) {
      return LibraryBackendKind.local;
    }
    return LibraryBackendKind.unavailable;
  }

  Future<void> refreshAll() async {
    final gen = ++_gen;
    final repo = _repo;
    final backend = _backendKind();
    if (repo == null) {
      if (!ref.mounted || gen != _gen) return;
      state = LibraryState(
        favoritesLoaded: true,
        playlistsLoaded: true,
        backend: backend,
      );
      return;
    }

    state = state.copyWith(
      busy: true,
      clearError: true,
      backend: backend,
    );

    final favRes = await repo.listFavorites();
    if (!ref.mounted || gen != _gen) return;
    final plRes = await repo.listPlaylists();
    if (!ref.mounted || gen != _gen) return;

    final error = favRes.messageOrNull ?? plRes.messageOrNull;
    final favorites = favRes.dataOrNull ?? const <FavoriteItem>[];
    final playlists = plRes.dataOrNull ?? const <PlaylistSummary>[];

    state = state.copyWith(
      favorites: favorites,
      favoriteVideoIds: favorites.map((f) => f.videoId).toSet(),
      playlists: playlists,
      favoritesLoaded: true,
      playlistsLoaded: true,
      busy: false,
      errorMessage: error,
      backend: backend,
    );
  }

  /// Returns whether the track is liked after the toggle.
  Future<LibraryResult<bool>> toggleFavorite(Track track) async {
    final repo = _repo;
    if (repo == null) {
      return const LibraryErr('Inicia sesión o entra como invitado.');
    }
    final meta = LibraryTrackMeta.fromTrack(track);
    final liked = state.isLiked(meta.videoId);
    state = state.copyWith(busy: true, clearError: true);

    if (liked) {
      final res = await repo.removeFavorite(meta.videoId);
      if (!ref.mounted) {
        return const LibraryErr('Sesión cerrada.');
      }
      if (!res.ok) {
        state = state.copyWith(busy: false, errorMessage: res.messageOrNull);
        return LibraryErr(res.messageOrNull ?? 'No se pudo quitar el favorito.');
      }
      final nextIds = Set<String>.from(state.favoriteVideoIds)
        ..remove(meta.videoId);
      final nextFavs =
          state.favorites.where((f) => f.videoId != meta.videoId).toList();
      state = state.copyWith(
        favoriteVideoIds: nextIds,
        favorites: nextFavs,
        busy: false,
      );
      return const LibraryOk(false);
    }

    final res = await repo.addFavorite(meta);
    if (!ref.mounted) {
      return const LibraryErr('Sesión cerrada.');
    }
    if (!res.ok) {
      state = state.copyWith(busy: false, errorMessage: res.messageOrNull);
      return LibraryErr(res.messageOrNull ?? 'No se pudo guardar el favorito.');
    }
    final item = res.dataOrNull!;
    final nextIds = Set<String>.from(state.favoriteVideoIds)..add(meta.videoId);
    state = state.copyWith(
      favoriteVideoIds: nextIds,
      favorites: [
        item,
        ...state.favorites.where((f) => f.videoId != meta.videoId),
      ],
      busy: false,
    );
    return const LibraryOk(true);
  }

  Future<LibraryResult<PlaylistSummary>> createPlaylist(String name) async {
    final repo = _repo;
    if (repo == null) {
      return const LibraryErr('Inicia sesión o entra como invitado.');
    }
    state = state.copyWith(busy: true, clearError: true);
    final res = await repo.createPlaylist(name);
    if (!ref.mounted) return res;
    if (!res.ok) {
      state = state.copyWith(busy: false, errorMessage: res.messageOrNull);
      return res;
    }
    final created = res.dataOrNull!;
    state = state.copyWith(
      playlists: [created, ...state.playlists],
      busy: false,
    );
    return res;
  }

  Future<LibraryResult<PlaylistSummary>> renamePlaylist(
    String playlistId,
    String name,
  ) async {
    final repo = _repo;
    if (repo == null) {
      return const LibraryErr('Inicia sesión o entra como invitado.');
    }
    state = state.copyWith(busy: true, clearError: true);
    final res = await repo.renamePlaylist(playlistId, name);
    if (!ref.mounted) return res;
    if (!res.ok) {
      state = state.copyWith(busy: false, errorMessage: res.messageOrNull);
      return res;
    }
    final updated = res.dataOrNull!;
    final previousCount = state.playlists
        .where((p) => p.id == playlistId)
        .map((p) => p.trackCount)
        .cast<int?>()
        .firstWhere((_) => true, orElse: () => null);
    final withCount = updated.copyWith(
      trackCount: previousCount ?? updated.trackCount,
    );
    state = state.copyWith(
      playlists: state.playlists
          .map((p) => p.id == playlistId ? withCount : p)
          .toList(),
      busy: false,
    );
    return LibraryOk(withCount);
  }

  Future<LibraryResult<LibraryDone>> deletePlaylist(String playlistId) async {
    final repo = _repo;
    if (repo == null) {
      return const LibraryErr('Inicia sesión o entra como invitado.');
    }
    state = state.copyWith(busy: true, clearError: true);
    final res = await repo.deletePlaylist(playlistId);
    if (!ref.mounted) return res;
    if (!res.ok) {
      state = state.copyWith(busy: false, errorMessage: res.messageOrNull);
      return res;
    }
    state = state.copyWith(
      playlists: state.playlists.where((p) => p.id != playlistId).toList(),
      busy: false,
    );
    return res;
  }

  Future<LibraryResult<List<PlaylistTrackItem>>> loadPlaylistTracks(
    String playlistId,
  ) async {
    final repo = _repo;
    if (repo == null) {
      return const LibraryErr('Inicia sesión o entra como invitado.');
    }
    return repo.listPlaylistTracks(playlistId);
  }

  Future<LibraryResult<PlaylistTrackItem>> addTrackToPlaylist(
    String playlistId,
    Track track,
  ) async {
    final repo = _repo;
    if (repo == null) {
      return const LibraryErr('Inicia sesión o entra como invitado.');
    }
    state = state.copyWith(busy: true, clearError: true);
    final res = await repo.addTrackToPlaylist(
      playlistId,
      LibraryTrackMeta.fromTrack(track),
    );
    if (!ref.mounted) return res;
    if (!res.ok) {
      state = state.copyWith(busy: false, errorMessage: res.messageOrNull);
      return res;
    }
    state = state.copyWith(
      playlists: state.playlists
          .map(
            (p) => p.id == playlistId
                ? p.copyWith(trackCount: p.trackCount + 1)
                : p,
          )
          .toList(),
      busy: false,
    );
    return res;
  }

  Future<LibraryResult<LibraryDone>> removeTrackFromPlaylist({
    required String playlistId,
    required String trackRowId,
  }) async {
    final repo = _repo;
    if (repo == null) {
      return const LibraryErr('Inicia sesión o entra como invitado.');
    }
    state = state.copyWith(busy: true, clearError: true);
    final res = await repo.removeTrackFromPlaylist(trackRowId);
    if (!ref.mounted) return res;
    if (!res.ok) {
      state = state.copyWith(busy: false, errorMessage: res.messageOrNull);
      return res;
    }
    state = state.copyWith(
      playlists: state.playlists
          .map(
            (p) => p.id == playlistId
                ? p.copyWith(
                    trackCount: (p.trackCount - 1).clamp(0, 1 << 30),
                  )
                : p,
          )
          .toList(),
      busy: false,
    );
    return res;
  }
}
