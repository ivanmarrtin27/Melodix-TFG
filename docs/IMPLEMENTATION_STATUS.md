# IMPLEMENTATION_STATUS — Melodix reingeniería

**Última actualización:** 2026-11-30  
**Branch:** `feat/meulify-inspired-rearch`

---

## FASE 0 — Docs / audit

| Entregable | Estado |
|------------|--------|
| Inspección workspace | DONE |
| Research Meulify / refs | DONE (ver REFERENCES.md; Namida/Harmonoid limitados) |
| Branch protección | DONE (`feat/meulify-inspired-rearch`) |
| `docs/AUDIT.md` | DONE |
| `docs/MIGRATION_PLAN.md` | DONE |
| `docs/FEATURE_PARITY.md` | DONE |
| `docs/ARCHITECTURE.md` | DONE |
| `docs/REFERENCES.md` | DONE |
| `docs/IMPLEMENTATION_STATUS.md` | DONE (este archivo) |

---

## FASE 1 — Architecture scaffolding

| Ítem | Estado | Notas |
|------|--------|-------|
| `lib/core/errors.dart` | DONE | Errores tipados dominio |
| Theme tokens centralizados | DONE | `MelodixColors` + `MelodixThemeMode` stub |
| Light / AMOLED stub API | DONE | API presente; dark = real |
| Feature-first keep | DONE | features/* intactos |
| Media interfaces | DONE | Media/Search/Playback/Artwork |
| Deezer + YT adapters | DONE | Wrappers thin sobre clients existentes |
| Local file provider stub | DONE | Interface ready |

---

## FASE 2 — Playback foundation

| Ítem | Estado | Notas |
|------|--------|-------|
| `just_audio` dep | DONE | Solo path B documentado |
| `audio_session` dep | DONE | Config futura local |
| `audio_service` dep | DONE | Placeholder; sin handler full aún |
| `PlaybackState` machine | DONE | Idle…Error + progress |
| `PlaybackController` | DONE | select/play/pause/stop + reportExternal |
| Bridge mini-player | DONE | Compatible con Home |
| IFrame session | DONE (F5) | `youtube_player` bridge |
| Local just_audio play | STUB | No escáner de archivos aún |

---

## F5 — Player IFrame

| Ítem | Estado | Notas |
|------|--------|-------|
| Paquete | DONE | **`youtube_player` ^4.0.3** (no `youtube_player_iframe` deprecado) |
| `player_queue.dart` + tests | DONE | next/prev/prefetch puros |
| `player_queue_controller` | DONE | resolve → cola → load IFrame |
| `youtube_iframe_bridge` | DONE | Un `YoutubePlayerController` en shell |
| Mini-player real | DONE | Embed ≥200×200; play/pause/next/prev |
| Full player sheet | DONE | Portada/vídeo, progress, controles |
| Home → resolve → videoId | DONE | Rails pasan siblings para prefetch |
| Navegación tabs sin matar sesión | DONE | Bridge en `MainShell` |
| Ad-gate | DEFERRED | F8 al final |

---

## F6 — Search UX

| Ítem | Estado | Notas |
|------|--------|-------|
| `SearchScreen` + providers | DONE | Debounce 450 ms, generation cancel |
| EF `youtube-search` | DONE | Solo vía `YoutubeSearchService` |
| Tap → `playTracks` / cola F5 | DONE | Resultados ya traen `videoId` |
| Historial SharedPreferences | DONE | Add / remove / clear |
| Lista performant | DONE | `ListView.builder` + `CoverArt` cache |
| Deezer covers | DONE | Enrich opcional si falta thumb |
| Ad-gate | DEFERRED | F8 al final |

---

## F7 — Library

| Ítem | Estado | Notas |
|------|--------|-------|
| Schema Supabase + RLS | KEEP | `favorites` / `playlists` / `playlist_tracks` |
| `SupabaseLibraryRepository` | DONE | anon+JWT only |
| `LocalLibraryStore` (guest) | DONE | SharedPreferences merge-ready |
| `LibraryController` Riverpod | DONE | Cloud vs local según auth |
| UI Biblioteca / Me gusta / detalle | DONE | ES + brand |
| Like + add-to-playlist | DONE | Buscar + full player |
| Tap → `playTracks` | DONE | Cola F5 |
| Ad-gate | DEFERRED | F8 al final |

---

## Producto existente (no regresionar)

| Feature | Estado |
|---------|--------|
| Auth Google / guest / Apple iOS | KEEP / OK |
| Home F4 Deezer | KEEP / OK (+ F5 play) |
| Tab Buscar | KEEP / OK (F6 real) |
| Tab Biblioteca | KEEP / OK (F7 real) |
| Perfil stub | KEEP |
| EF youtube-search | KEEP |
| Ad-gate UI | DEFERRED F8 |

---

## Validación (2026-11-30 F7)

| Check | Estado |
|-------|--------|
| `flutter analyze` | DONE — limpio |
| `flutter test` | DONE — 35 tests passed |
| Smoke Biblioteca / like emulador | Manual (humano) |

---

## Próxima sesión (honesta)

1. **F8 Ad-gate** (al final) — anuncio simulado + RPC.
2. Smoke: Biblioteca; Buscar → like; Home → IFrame.
3. Luego F9 QA / defensa.

## Bloqueadores

- Cuota / billing YouTube Data API (humano).
- Smoke Google Sign-In + F5 en emulador (manual).
- iOS build sin macOS.
- Working tree grande pre-existente (RN deletes + Flutter untracked) — commits por capas.
