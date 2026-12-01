# Plan de fases — Melodix (Flutter)

Cliente único: `melodix_flutter/`. Backend: `supabase/` (sin cambio de producto).

| Fase | Objetivo | Estado |
|------|----------|--------|
| **F0** Docs / constitución / anteproyecto MD | DONE |
| **F1** Scaffold Flutter + tema + tabs + **API música** | DONE |
| **F2** Auth + guest + shell (`supabase_flutter` + `.env`) | DONE |
| **F4** Home urbano UI (catálogo Deezer ya en API) | **DONE** |
| **F5** Player IFrame oficial + cola/prefetch | **DONE** (2026-11-30) |
| **F6** Búsqueda UX (EF ya cableada) | **DONE** (2026-11-30) |
| **F7** Biblioteca (favoritos / playlists) | **DONE** (2026-11-30) |
| **F8** Ad-gate 24 h (RPC `mark_ad_watched` + anuncio simulado) | **Al final** (diferido; no ahora) |
| **F9** QA / defensa / APK preview | Pendiente |

> **Decisión 2026-11-28:** el anuncio simulado + gate 24 h **no** se implementa ahora. Requisito de producto **conservado**; se hace **al final** (F8), tras UI/player/biblioteca y antes de QA/defensa. La antigua “F3 Ad-gate” queda absorbida en F8.

## F2 — qué incluye (cerrado)

- Auth full-bleed: Continuar con Google; Continuar con Apple **solo iOS**; Entrar sin iniciar sesión (guest).
- Sin email/password en UI.
- `AuthStatus`: loading | authenticated | guest | signedOut; guest en SharedPreferences.
- go_router: sin sesión/guest → `/auth`; con sesión/guest → tabs; `/auth` con sesión → home.
- MainShell 4 tabs stub vacíos (Inicio · Buscar · Biblioteca · Perfil); `lib/features/music/**` intacto.
- Google: `signInWithIdToken` (requiere Client IDs humanos — `docs/oauth-google-setup.md`).
- **Ad-gate 24 h NO en F2** → diferido a **F8 (al final)**.

## F8 — Ad-gate (al final; no implementar aún)

- Anuncio simulado + validez 24 h.
- Cuentas reales: RPC/`last_ad_watched_at` server-side (no solo local).
- Guest: política a definir en spec 003 (local o bloquear igual).
- Infra RPC ya existe en Supabase; falta UI + cableado en cliente.

## F4 — Home (cerrado)

- UI Home urbana: saludo ES, hero álbum, rails horizontales (tracks/álbumes/artistas), Top urbano.
- Cableado a `homeCatalogProvider` (Deezer covers/charts; sin audio full).
- Tap → `nowPlayingStubProvider` + mini-player stub (cover/título/artista); snackbar “player en F5”.
- Sin IFrame / cola real (F5). Sin ad-gate (F8). Buscar/Biblioteca/Perfil siguen stub.
- DoD: `flutter analyze` limpio; tests Home + greeting + shell guest OK.

## F5 — Player IFrame (cerrado 2026-11-30)

- Paquete: `youtube_player` (sucesor de `youtube_player_iframe`).
- Home tap → `resolve_playback` → cola local + prefetch videoId → IFrame visible ≥200×200.
- Mini-player real + full sheet (portada/vídeo); sesión vive en shell (tabs no matan playback).
- Ad-gate sigue diferido a F8.

## F6 — Search (cerrado 2026-11-30)

- UI Buscar ES: debounce 450 ms, cancel stale, loading/error/empty.
- EF `youtube-search` vía `YoutubeSearchService` (sin scrape; key solo servidor).
- Tap → `playTracks` (cola F5 / IFrame). Historial local SharedPreferences + borrar.
- Covers: thumbs YT + enrich Deezer opcional si falta thumbnail.
- DoD: analyze limpio; tests search history/controller/screen.

## F7 — qué incluye (cerrado)

- Biblioteca UI: Me gusta + playlists (crear/listar/abrir/añadir/quitar).
- Auth → Supabase RLS (`favorites` / `playlists` / `playlist_tracks`); guest → SharedPreferences local (merge-ready).
- Toggle favorito + añadir a playlist desde Buscar y player full.
- Tap pista → `playTracks` (cola F5). Ad-gate sigue diferido a F8.

## F8 — siguiente (Ad-gate al final)

- Anuncio simulado + RPC `mark_ad_watched` + bloqueo 24 h.

## F1 — qué incluye (cerrado)

- App shell base, tema dark/`#e11d2e`, deps.
- `lib/features/music/`: Deezer client, `youtube-search` invoke, resolve/match, home catalog, providers.

## Skills

- `.agents/skills/flutter-skill` al implementar UI Flutter.
- `.agents/skills/e2e-testing` si se añaden pruebas e2e.

## Nota histórica

Hubo un prototipo Expo/RN (2026). Fue **eliminado** en el reset limpio 2026-11-28; la lógica de música útil está en Dart.
