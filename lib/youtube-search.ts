import { supabase, isSupabaseConfigured } from '@/lib/supabase';
import type { Track } from '@/types/track';
import type {
  YoutubeSearchFailure,
  YoutubeSearchResult,
  YoutubeSearchSuccess,
} from '@/types/youtube-search';

export const SEARCH_DEBOUNCE_MS = 450;
export const SEARCH_MAX_RESULTS = 15;

/** Map Data API / Edge result → player Track (pure). */
export function mapSearchResultToTrack(result: YoutubeSearchResult): Track {
  return {
    videoId: result.videoId,
    title: decodeHtmlEntities(result.title),
    artist: decodeHtmlEntities(result.channelTitle),
    thumbnailUrl: result.thumbnailUrl ?? undefined,
  };
}

export function mapSearchResultsToTracks(
  results: YoutubeSearchResult[],
): Track[] {
  return results.map(mapSearchResultToTrack);
}

/** YouTube titles often arrive with HTML entities (&amp; etc.). */
export function decodeHtmlEntities(value: string): string {
  return value
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&#x27;/g, "'")
    .replace(/&#(\d+);/g, (_, code: string) =>
      String.fromCharCode(Number(code)),
    );
}

export function messageForSearchError(
  code: string | undefined,
  fallback?: string,
): string {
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

export type SearchInvokeResult =
  | { ok: true; data: YoutubeSearchSuccess }
  | { ok: false; code: string; message: string };

/**
 * Calls Edge Function `youtube-search` via supabase-js.
 * With session → JWT; guest/no session → anon key (normal). Never sends YouTube API key.
 */
export async function searchYoutube(
  query: string,
  maxResults: number = SEARCH_MAX_RESULTS,
): Promise<SearchInvokeResult> {
  const q = query.trim();
  if (q.length < 1) {
    return {
      ok: false,
      code: 'invalid_query',
      message: messageForSearchError('invalid_query'),
    };
  }

  if (!isSupabaseConfigured) {
    return {
      ok: false,
      code: 'misconfigured',
      message: 'Supabase no está configurado en la app.',
    };
  }

  try {
    const { data, error } = await supabase.functions.invoke<
      YoutubeSearchSuccess | YoutubeSearchFailure
    >('youtube-search', {
      body: { q, maxResults },
    });

    if (error) {
      // functions.invoke may put JSON error body on context; prefer parsed message.
      const ctx = error as { context?: Response; message?: string };
      let code = 'unknown';
      let message = messageForSearchError('unknown');

      if (ctx.context) {
        try {
          const payload = (await ctx.context.json()) as YoutubeSearchFailure;
          code = payload.error ?? code;
          message = messageForSearchError(code, payload.message);
        } catch {
          message = messageForSearchError('network', error.message);
          code = 'network';
        }
      } else if (error.message) {
        message = messageForSearchError('network', error.message);
        code = 'network';
      }

      return { ok: false, code, message };
    }

    if (!data || !('results' in data) || !Array.isArray(data.results)) {
      if (data && 'error' in data) {
        const fail = data as YoutubeSearchFailure;
        return {
          ok: false,
          code: fail.error,
          message: messageForSearchError(fail.error, fail.message),
        };
      }
      return {
        ok: false,
        code: 'unknown',
        message: messageForSearchError('unknown'),
      };
    }

    return { ok: true, data: data as YoutubeSearchSuccess };
  } catch {
    return {
      ok: false,
      code: 'network',
      message: messageForSearchError('network'),
    };
  }
}
