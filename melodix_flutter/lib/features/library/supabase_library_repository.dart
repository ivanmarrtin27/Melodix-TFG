import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase_bootstrap.dart';
import 'library_models.dart';
import 'library_repository.dart';
import 'library_result.dart';

/// Cloud library via anon+JWT client only (RLS owner policies).
class SupabaseLibraryRepository implements LibraryRepository {
  SupabaseLibraryRepository({this.client, required this.userId});

  final String userId;
  final SupabaseClient? client;

  SupabaseClient get _sb {
    final c = client ??
        (melodixSupabaseReady ? Supabase.instance.client : null);
    if (c == null) {
      throw StateError('Supabase no está listo.');
    }
    return c;
  }

  LibraryErr<T> _notReady<T>() => const LibraryErr(
        'Supabase no está configurado. Revisa tu fichero .env.',
      );

  String _mapDup(String message, String fallback) {
    if (message.toLowerCase().contains('duplicate')) {
      return 'Esta pista ya está en la lista.';
    }
    return fallback;
  }

  @override
  Future<LibraryResult<List<FavoriteItem>>> listFavorites() async {
    if (!melodixSupabaseReady && client == null) return _notReady();
    try {
      final rows = await _sb
          .from('favorites')
          .select()
          .order('created_at', ascending: false);
      final list = (rows as List<dynamic>)
          .whereType<Map>()
          .map((e) => FavoriteItem.fromSupabase(Map<String, dynamic>.from(e)))
          .toList();
      return LibraryOk(list);
    } catch (_) {
      return const LibraryErr('No se pudieron cargar los favoritos.');
    }
  }

  @override
  Future<LibraryResult<bool>> isFavorite(String videoId) async {
    if (!melodixSupabaseReady && client == null) return _notReady();
    try {
      final row = await _sb
          .from('favorites')
          .select('id')
          .eq('video_id', videoId)
          .maybeSingle();
      return LibraryOk(row != null);
    } catch (_) {
      return const LibraryErr('No se pudo comprobar el favorito.');
    }
  }

  @override
  Future<LibraryResult<FavoriteItem>> addFavorite(LibraryTrackMeta meta) async {
    if (!melodixSupabaseReady && client == null) return _notReady();
    try {
      final row = await _sb
          .from('favorites')
          .insert({
            'user_id': userId,
            'video_id': meta.videoId,
            'title': meta.title,
            'channel_title': meta.channelTitle,
            'thumbnail_url': meta.thumbnailUrl,
          })
          .select()
          .single();
      return LibraryOk(
        FavoriteItem.fromSupabase(Map<String, dynamic>.from(row)),
      );
    } on PostgrestException catch (e) {
      return LibraryErr(_mapDup(e.message, 'No se pudo guardar el favorito.'));
    } catch (_) {
      return const LibraryErr('No se pudo guardar el favorito.');
    }
  }

  @override
  Future<LibraryResult<LibraryDone>> removeFavorite(String videoId) async {
    if (!melodixSupabaseReady && client == null) return _notReady();
    try {
      await _sb.from('favorites').delete().eq('video_id', videoId);
      return const LibraryOk<LibraryDone>(true);
    } catch (_) {
      return const LibraryErr('No se pudo quitar el favorito.');
    }
  }

  @override
  Future<LibraryResult<List<PlaylistSummary>>> listPlaylists() async {
    if (!melodixSupabaseReady && client == null) return _notReady();
    try {
      final playlists = await _sb
          .from('playlists')
          .select()
          .eq('user_id', userId)
          .order('updated_at', ascending: false);
      final rows = (playlists as List<dynamic>).whereType<Map>().toList();
      if (rows.isEmpty) return const LibraryOk([]);

      final ids = rows.map((r) => r['id'] as String).toList();
      final counts = <String, int>{};
      try {
        final trackRows = await _sb
            .from('playlist_tracks')
            .select('playlist_id')
            .inFilter('playlist_id', ids);
        for (final row in (trackRows as List<dynamic>).whereType<Map>()) {
          final id = row['playlist_id'] as String?;
          if (id == null) continue;
          counts[id] = (counts[id] ?? 0) + 1;
        }
      } catch (_) {
        // Counts optional — still return playlists.
      }

      return LibraryOk(
        rows
            .map(
              (r) => PlaylistSummary.fromSupabase(
                Map<String, dynamic>.from(r),
                trackCount: counts[r['id'] as String] ?? 0,
              ),
            )
            .toList(),
      );
    } catch (_) {
      return const LibraryErr('No se pudieron cargar las playlists.');
    }
  }

  @override
  Future<LibraryResult<PlaylistSummary>> getPlaylist(String playlistId) async {
    if (!melodixSupabaseReady && client == null) return _notReady();
    try {
      final row = await _sb
          .from('playlists')
          .select()
          .eq('id', playlistId)
          .maybeSingle();
      if (row == null) {
        return const LibraryErr('No se encontró la playlist.');
      }
      return LibraryOk(
        PlaylistSummary.fromSupabase(Map<String, dynamic>.from(row)),
      );
    } catch (_) {
      return const LibraryErr('No se encontró la playlist.');
    }
  }

  @override
  Future<LibraryResult<PlaylistSummary>> createPlaylist(String name) async {
    if (!melodixSupabaseReady && client == null) return _notReady();
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return const LibraryErr('El nombre no puede estar vacío.');
    }
    try {
      final row = await _sb
          .from('playlists')
          .insert({'user_id': userId, 'name': trimmed})
          .select()
          .single();
      return LibraryOk(
        PlaylistSummary.fromSupabase(Map<String, dynamic>.from(row)),
      );
    } catch (_) {
      return const LibraryErr('No se pudo crear la playlist.');
    }
  }

  @override
  Future<LibraryResult<PlaylistSummary>> renamePlaylist(
    String playlistId,
    String name,
  ) async {
    if (!melodixSupabaseReady && client == null) return _notReady();
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return const LibraryErr('El nombre no puede estar vacío.');
    }
    try {
      final row = await _sb
          .from('playlists')
          .update({'name': trimmed})
          .eq('id', playlistId)
          .select()
          .single();
      return LibraryOk(
        PlaylistSummary.fromSupabase(Map<String, dynamic>.from(row)),
      );
    } catch (_) {
      return const LibraryErr('No se pudo renombrar la playlist.');
    }
  }

  @override
  Future<LibraryResult<LibraryDone>> deletePlaylist(String playlistId) async {
    if (!melodixSupabaseReady && client == null) return _notReady();
    try {
      await _sb.from('playlists').delete().eq('id', playlistId);
      return const LibraryOk<LibraryDone>(true);
    } catch (_) {
      return const LibraryErr('No se pudo borrar la playlist.');
    }
  }

  @override
  Future<LibraryResult<List<PlaylistTrackItem>>> listPlaylistTracks(
    String playlistId,
  ) async {
    if (!melodixSupabaseReady && client == null) return _notReady();
    try {
      final rows = await _sb
          .from('playlist_tracks')
          .select()
          .eq('playlist_id', playlistId)
          .order('position', ascending: true)
          .order('added_at', ascending: true);
      final list = (rows as List<dynamic>)
          .whereType<Map>()
          .map(
            (e) => PlaylistTrackItem.fromSupabase(Map<String, dynamic>.from(e)),
          )
          .toList();
      return LibraryOk(list);
    } catch (_) {
      return const LibraryErr('No se pudieron cargar las pistas.');
    }
  }

  @override
  Future<LibraryResult<PlaylistTrackItem>> addTrackToPlaylist(
    String playlistId,
    LibraryTrackMeta meta,
  ) async {
    if (!melodixSupabaseReady && client == null) return _notReady();
    try {
      final existing = await _sb
          .from('playlist_tracks')
          .select('position')
          .eq('playlist_id', playlistId)
          .order('position', ascending: false)
          .limit(1);
      final existingList = existing as List<dynamic>;
      final nextPosition = existingList.isEmpty
          ? 0
          : ((existingList.first as Map)['position'] as num? ?? 0).toInt() + 1;

      final row = await _sb
          .from('playlist_tracks')
          .insert({
            'playlist_id': playlistId,
            'user_id': userId,
            'video_id': meta.videoId,
            'title': meta.title,
            'channel_title': meta.channelTitle,
            'thumbnail_url': meta.thumbnailUrl,
            'position': nextPosition,
          })
          .select()
          .single();
      return LibraryOk(
        PlaylistTrackItem.fromSupabase(Map<String, dynamic>.from(row)),
      );
    } on PostgrestException catch (e) {
      return LibraryErr(
        _mapDup(e.message, 'No se pudo añadir a la playlist.'),
      );
    } catch (_) {
      return const LibraryErr('No se pudo añadir a la playlist.');
    }
  }

  @override
  Future<LibraryResult<LibraryDone>> removeTrackFromPlaylist(String trackRowId) async {
    if (!melodixSupabaseReady && client == null) return _notReady();
    try {
      await _sb.from('playlist_tracks').delete().eq('id', trackRowId);
      return const LibraryOk<LibraryDone>(true);
    } catch (_) {
      return const LibraryErr('No se pudo quitar la pista.');
    }
  }
}
