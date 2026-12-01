# Melodix — cliente Flutter (documento de producto)

> El repo es **Flutter-only** desde el reset 2026-11-28. Este archivo resume arquitectura y fases; ya no hay árbol Expo de referencia.

## Objetivo

App freemium Android-first con:

- Auth / guest + gate 24 h (Supabase)
- Home urbano (Deezer covers/charts → resolve YouTube)
- Búsqueda vía Edge Function `youtube-search`
- Reproducción con IFrame oficial (visible)
- Biblioteca (favoritos / playlists)

## Mapa 1:1 backend

| Capacidad | Ubicación |
|-----------|-----------|
| Auth / perfiles | Supabase Auth + migraciones |
| Ad-gate | RPC `mark_ad_watched` |
| Búsqueda YT | `supabase/functions/youtube-search` |
| Library schema | migraciones playlists/favorites |
| Covers / charts | Deezer HTTP desde Flutter (`DeezerClient`) |

## API música (cliente)

Raíz: `melodix_flutter/lib/features/music/`

| Módulo | Rol |
|--------|-----|
| `youtube_search_service.dart` | `functions.invoke('youtube-search')` + mapeo a `Track` |
| `deezer_client.dart` | Charts / search / albums (sin audio full) |
| `resolve_match.dart` | Scoring puro título+artista |
| `resolve_playback.dart` | Resolve → `videoId` (sin demos ajenas) |
| `home_catalog.dart` + `home_brand.dart` | Catálogo urbano ES/LATAM |
| `models/` | `Track`, YouTube search, Deezer hits |
| `music_providers.dart` | Riverpod |

## Fases

Ver `docs/plan-fases.md`. Estado: F1 + API música DONE → F2 Auth.

## Reglas que no cambian

- No scraping / yt-dlp / innertube
- Key YouTube solo en secretos EF
- Player visible
- Docs ES / código EN
