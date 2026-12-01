import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/env.dart';
import 'models/track.dart';
import 'models/youtube_search.dart';

const searchDebounceMs = 450;
const searchMaxResults = 15;

/// Map Data API / Edge result → player Track (pure).
Track mapSearchResultToTrack(YoutubeSearchResult result) {
  return Track(
    videoId: result.videoId,
    title: decodeHtmlEntities(result.title),
    artist: decodeHtmlEntities(result.channelTitle),
    thumbnailUrl: result.thumbnailUrl,
  );
}

List<Track> mapSearchResultsToTracks(List<YoutubeSearchResult> results) {
  return results.map(mapSearchResultToTrack).toList();
}

/// YouTube titles often arrive with HTML entities (&amp; etc.).
String decodeHtmlEntities(String value) {
  return value
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&#x27;', "'")
      .replaceAllMapped(RegExp(r'&#(\d+);'), (m) {
        final code = int.tryParse(m.group(1) ?? '');
        if (code == null) return m.group(0)!;
        return String.fromCharCode(code);
      });
}

String messageForSearchError(String? code, [String? fallback]) {
  switch (code) {
    case 'missing_auth':
    case 'invalid_auth':
      return 'No se pudo autorizar la búsqueda. Revisa la configuración de Supabase.';
    case 'rate_limited':
      return 'Demasiadas búsquedas. Espera un minuto.';
    case 'misconfigured':
      return 'La búsqueda no está configurada aún (falta la API key en el servidor).';
    case 'invalid_query':
      return fallback ?? 'Escribe algo para buscar.';
    case 'quota_exceeded':
      return 'Cuota de YouTube agotada por hoy. Prueba más tarde.';
    case 'upstream_error':
      return 'YouTube no respondió bien. Inténtalo de nuevo.';
    case 'network':
      return 'Sin conexión. Revisa tu red e inténtalo.';
    default:
      return fallback ?? 'No se pudo buscar. Inténtalo de nuevo.';
  }
}

sealed class SearchInvokeResult {
  const SearchInvokeResult();
}

class SearchInvokeOk extends SearchInvokeResult {
  const SearchInvokeOk(this.data);
  final YoutubeSearchSuccess data;
}

class SearchInvokeErr extends SearchInvokeResult {
  const SearchInvokeErr({required this.code, required this.message});
  final String code;
  final String message;
}

/// Calls Edge Function `youtube-search` via supabase_flutter.
/// With session → JWT; guest/no session → anon key. Never sends YouTube API key.
class YoutubeSearchService {
  YoutubeSearchService({this.client});

  /// Optional inject for tests; otherwise uses [Supabase.instance].
  final SupabaseClient? client;

  SupabaseClient? get _supabase {
    if (client != null) return client;
    if (!MelodixEnv.hasSupabaseConfig) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  Future<SearchInvokeResult> search(
    String query, {
    int maxResults = searchMaxResults,
  }) async {
    final q = query.trim();
    if (q.isEmpty) {
      return SearchInvokeErr(
        code: 'invalid_query',
        message: messageForSearchError('invalid_query'),
      );
    }

    final client = _supabase;
    if (client == null) {
      return const SearchInvokeErr(
        code: 'misconfigured',
        message: 'Supabase no está configurado en la app.',
      );
    }

    try {
      final response = await client.functions.invoke(
        'youtube-search',
        body: {'q': q, 'maxResults': maxResults},
      );

      final data = response.data;
      Map<String, dynamic>? map;
      if (data is Map<String, dynamic>) {
        map = data;
      } else if (data is Map) {
        map = Map<String, dynamic>.from(data);
      } else if (data is String) {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) {
          map = decoded;
        } else if (decoded is Map) {
          map = Map<String, dynamic>.from(decoded);
        }
      }

      if (map == null) {
        return SearchInvokeErr(
          code: 'unknown',
          message: messageForSearchError('unknown'),
        );
      }

      if (map.containsKey('results') && map['results'] is List) {
        return SearchInvokeOk(YoutubeSearchSuccess.fromJson(map));
      }

      if (map.containsKey('error')) {
        final fail = YoutubeSearchFailure.fromJson(map);
        return SearchInvokeErr(
          code: fail.error,
          message: messageForSearchError(fail.error, fail.message),
        );
      }

      return SearchInvokeErr(
        code: 'unknown',
        message: messageForSearchError('unknown'),
      );
    } on FunctionException catch (e) {
      final details = e.details;
      if (details is Map) {
        final fail = YoutubeSearchFailure.fromJson(
          Map<String, dynamic>.from(details),
        );
        return SearchInvokeErr(
          code: fail.error,
          message: messageForSearchError(fail.error, fail.message),
        );
      }
      return SearchInvokeErr(
        code: 'network',
        message: messageForSearchError('network', e.toString()),
      );
    } catch (_) {
      return SearchInvokeErr(
        code: 'network',
        message: messageForSearchError('network'),
      );
    }
  }
}
