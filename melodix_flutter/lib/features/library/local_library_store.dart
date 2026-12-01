import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'library_models.dart';
import 'library_repository.dart';
import 'library_result.dart';

/// Guest library in SharedPreferences — merge-ready shape for later sync.
///
/// Authenticated users use [SupabaseLibraryRepository] instead (RLS).
class LocalLibraryStore implements LibraryRepository {
  LocalLibraryStore({this.prefs, Random? random}) : _random = random ?? Random();

  static const storageKey = 'melodix_guest_library_v1';

  /// Optional inject for tests; otherwise lazy [SharedPreferences.getInstance].
  SharedPreferences? prefs;
  final Random _random;

  Future<SharedPreferences> _ensurePrefs() async {
    return prefs ??= await SharedPreferences.getInstance();
  }

  String _newId() {
    final ts = DateTime.now().toUtc().microsecondsSinceEpoch;
    final n = _random.nextInt(1 << 32);
    return 'local_${ts}_$n';
  }

  Future<_GuestBlob> _load() async {
    final prefs = await _ensurePrefs();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return const _GuestBlob();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return _GuestBlob.fromJson(map);
    } catch (_) {
      return const _GuestBlob();
    }
  }

  Future<void> _save(_GuestBlob blob) async {
    final prefs = await _ensurePrefs();
    await prefs.setString(storageKey, jsonEncode(blob.toJson()));
  }

  @override
  Future<LibraryResult<List<FavoriteItem>>> listFavorites() async {
    final blob = await _load();
    final sorted = List<FavoriteItem>.from(blob.favorites)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return LibraryOk(sorted);
  }

  @override
  Future<LibraryResult<bool>> isFavorite(String videoId) async {
    final blob = await _load();
    return LibraryOk(blob.favorites.any((f) => f.videoId == videoId));
  }

  @override
  Future<LibraryResult<FavoriteItem>> addFavorite(LibraryTrackMeta meta) async {
    final blob = await _load();
    final existing = blob.favorites.where((f) => f.videoId == meta.videoId);
    if (existing.isNotEmpty) {
      return LibraryOk(existing.first);
    }
    final item = FavoriteItem(
      id: _newId(),
      videoId: meta.videoId,
      title: meta.title,
      channelTitle: meta.channelTitle,
      thumbnailUrl: meta.thumbnailUrl,
      createdAt: DateTime.now().toUtc(),
    );
    await _save(blob.copyWith(favorites: [...blob.favorites, item]));
    return LibraryOk(item);
  }

  @override
  Future<LibraryResult<LibraryDone>> removeFavorite(String videoId) async {
    final blob = await _load();
    await _save(
      blob.copyWith(
        favorites:
            blob.favorites.where((f) => f.videoId != videoId).toList(),
      ),
    );
    return const LibraryOk<LibraryDone>(true);
  }

  @override
  Future<LibraryResult<List<PlaylistSummary>>> listPlaylists() async {
    final blob = await _load();
    final sorted = List<LocalPlaylist>.from(blob.playlists)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return LibraryOk(sorted.map((p) => p.toSummary()).toList());
  }

  @override
  Future<LibraryResult<PlaylistSummary>> getPlaylist(String playlistId) async {
    final blob = await _load();
    final match = blob.playlists.where((p) => p.id == playlistId);
    if (match.isEmpty) {
      return const LibraryErr('No se encontró la playlist.');
    }
    return LibraryOk(match.first.toSummary());
  }

  @override
  Future<LibraryResult<PlaylistSummary>> createPlaylist(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return const LibraryErr('El nombre no puede estar vacío.');
    }
    final now = DateTime.now().toUtc();
    final playlist = LocalPlaylist(
      id: _newId(),
      name: trimmed,
      createdAt: now,
      updatedAt: now,
    );
    final blob = await _load();
    await _save(blob.copyWith(playlists: [...blob.playlists, playlist]));
    return LibraryOk(playlist.toSummary());
  }

  @override
  Future<LibraryResult<PlaylistSummary>> renamePlaylist(
    String playlistId,
    String name,
  ) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return const LibraryErr('El nombre no puede estar vacío.');
    }
    final blob = await _load();
    final idx = blob.playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) {
      return const LibraryErr('No se encontró la playlist.');
    }
    final next = List<LocalPlaylist>.from(blob.playlists);
    next[idx] = next[idx].copyWith(
      name: trimmed,
      updatedAt: DateTime.now().toUtc(),
    );
    await _save(blob.copyWith(playlists: next));
    return LibraryOk(next[idx].toSummary());
  }

  @override
  Future<LibraryResult<LibraryDone>> deletePlaylist(String playlistId) async {
    final blob = await _load();
    await _save(
      blob.copyWith(
        playlists: blob.playlists.where((p) => p.id != playlistId).toList(),
      ),
    );
    return const LibraryOk<LibraryDone>(true);
  }

  @override
  Future<LibraryResult<List<PlaylistTrackItem>>> listPlaylistTracks(
    String playlistId,
  ) async {
    final blob = await _load();
    final match = blob.playlists.where((p) => p.id == playlistId);
    if (match.isEmpty) {
      return const LibraryErr('No se encontró la playlist.');
    }
    final tracks = List<PlaylistTrackItem>.from(match.first.tracks)
      ..sort((a, b) {
        final byPos = a.position.compareTo(b.position);
        if (byPos != 0) return byPos;
        return a.addedAt.compareTo(b.addedAt);
      });
    return LibraryOk(tracks);
  }

  @override
  Future<LibraryResult<PlaylistTrackItem>> addTrackToPlaylist(
    String playlistId,
    LibraryTrackMeta meta,
  ) async {
    final blob = await _load();
    final idx = blob.playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) {
      return const LibraryErr('No se encontró la playlist.');
    }
    final playlist = blob.playlists[idx];
    if (playlist.tracks.any((t) => t.videoId == meta.videoId)) {
      return const LibraryErr('Esta pista ya está en la lista.');
    }
    final nextPos = playlist.tracks.isEmpty
        ? 0
        : playlist.tracks.map((t) => t.position).reduce((a, b) => a > b ? a : b) +
            1;
    final item = PlaylistTrackItem(
      id: _newId(),
      playlistId: playlistId,
      videoId: meta.videoId,
      title: meta.title,
      channelTitle: meta.channelTitle,
      thumbnailUrl: meta.thumbnailUrl,
      position: nextPos,
      addedAt: DateTime.now().toUtc(),
    );
    final next = List<LocalPlaylist>.from(blob.playlists);
    next[idx] = playlist.copyWith(
      tracks: [...playlist.tracks, item],
      updatedAt: DateTime.now().toUtc(),
    );
    await _save(blob.copyWith(playlists: next));
    return LibraryOk(item);
  }

  @override
  Future<LibraryResult<LibraryDone>> removeTrackFromPlaylist(String trackRowId) async {
    final blob = await _load();
    final next = <LocalPlaylist>[];
    var found = false;
    for (final p in blob.playlists) {
      if (!p.tracks.any((t) => t.id == trackRowId)) {
        next.add(p);
        continue;
      }
      found = true;
      next.add(
        p.copyWith(
          tracks: p.tracks.where((t) => t.id != trackRowId).toList(),
          updatedAt: DateTime.now().toUtc(),
        ),
      );
    }
    if (!found) {
      return const LibraryErr('No se pudo quitar la pista.');
    }
    await _save(blob.copyWith(playlists: next));
    return const LibraryOk<LibraryDone>(true);
  }

  /// Clears guest library (optional; not called on logout of guest flag alone).
  Future<void> clearAll() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(storageKey);
  }
}

class _GuestBlob {
  const _GuestBlob({
    this.favorites = const [],
    this.playlists = const [],
  });

  final List<FavoriteItem> favorites;
  final List<LocalPlaylist> playlists;

  _GuestBlob copyWith({
    List<FavoriteItem>? favorites,
    List<LocalPlaylist>? playlists,
  }) {
    return _GuestBlob(
      favorites: favorites ?? this.favorites,
      playlists: playlists ?? this.playlists,
    );
  }

  Map<String, dynamic> toJson() => {
        'version': 1,
        'favorites': favorites.map((f) => f.toJson()).toList(),
        'playlists': playlists.map((p) => p.toJson()).toList(),
      };

  factory _GuestBlob.fromJson(Map<String, dynamic> json) {
    final favs = json['favorites'] as List<dynamic>? ?? const [];
    final pls = json['playlists'] as List<dynamic>? ?? const [];
    return _GuestBlob(
      favorites: favs
          .whereType<Map>()
          .map((e) => FavoriteItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      playlists: pls
          .whereType<Map>()
          .map((e) => LocalPlaylist.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
