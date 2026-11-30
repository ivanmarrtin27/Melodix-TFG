# AUDIT — Melodix (reingeniería inspirada en Meulify 2.0)

**Fecha:** 2026-11-30  
**Branch:** `feat/meulify-inspired-rearch`  
**Alcance:** inspección del workspace actual (Flutter-only) + clasificación keep/refactor/migrate/replace/delete.

---

## 1. Resumen ejecutivo

Melodix ya es un cliente **Flutter-only** con Auth (Google/guest), shell de 4 tabs, Home urbana (Deezer) y capa de música (Deezer + Edge Function `youtube-search`). El player real (IFrame YouTube) aún no existe; el mini-player es stub.

La reingeniería **no** copia Meulify (navegador multi-fuente / scraping). Melodix mantiene el contrato legal: **YouTube Data API + IFrame oficial** + Deezer metadata + (futuro) archivos locales vía `just_audio`.

| Área | Estado | Clasificación |
|------|--------|---------------|
| Cliente Flutter scaffold | DONE | **KEEP** |
| Auth Google / guest / Apple iOS | DONE | **KEEP** |
| Home F4 (Deezer rails) | DONE | **KEEP** (+ cablear a PlaybackController) |
| Mini-player stub | DONE (sin audio) | **REFACTOR** → estado real |
| Buscar / Biblioteca / Perfil | Stubs | **MIGRATE** (UI real en F6/F7) |
| Music API (Deezer, YT search, resolve) | DONE | **KEEP** + adapters `MediaProvider` |
| Player IFrame | Pendiente F5 | **MIGRATE** (nuevo) |
| Local files / just_audio | No existe | **MIGRATE** (stub → real, solo local/streams autorizados) |
| Ad-gate 24 h | Infra RPC sí; UI no | **KEEP infra** / **diferir UI a F8** |
| Expo/RN | Eliminado | **DELETE-justified** (ya hecho) |
| Skills RN / radon-mcp | Residuos en working tree | **DELETE-justified** |

---

## 2. Estructura del workspace

```
Melodix-App-v0.1/
├── melodix_flutter/          # Cliente único (Flutter 3.x)
│   ├── lib/
│   │   ├── core/             # env, supabase bootstrap (+ ampliación F1)
│   │   ├── theme/            # MelodixColors / ThemeData
│   │   ├── router/           # go_router shell
│   │   └── features/
│   │       ├── auth/
│   │       ├── home/         # F4 DONE
│   │       ├── music/        # Deezer, YT search, resolve
│   │       ├── search/       # stub
│   │       ├── library/      # stub
│   │       ├── profile/      # stub + logout
│   │       └── shell/        # MainShell, mini-player stub
│   ├── android/              # package com.melodix.app.melodix
│   ├── ios/                  # presente; build iOS requiere macOS/Xcode
│   └── test/
├── supabase/
│   ├── migrations/           # profiles, ad-gate RPC, playlists/favorites
│   └── functions/youtube-search/
├── docs/                     # constitución, plan-fases, specs, OAuth…
├── assets/branding/          # logo (también en melodix_flutter/assets)
├── AGENTS.md / MEMORY.md / README.md
└── (RN/Expo eliminado del árbol útil; working tree aún muestra deletes)
```

**Git:** `master` al día con `origin/master` en commits antiguos (Expo). El trabajo Flutter-only está **sin commitear** en gran parte. Branch de protección: `feat/meulify-inspired-rearch`.

---

## 3. Dependencias cliente (`pubspec.yaml`)

| Paquete | Uso | Clasificación |
|---------|-----|---------------|
| `flutter_riverpod` | Estado | KEEP |
| `go_router` | Navegación shell | KEEP |
| `supabase_flutter` | Auth + EF invoke | KEEP |
| `flutter_dotenv` | `.env` local | KEEP |
| `shared_preferences` | Guest flag | KEEP |
| `http` | Deezer HTTP | KEEP |
| `google_sign_in` / `sign_in_with_apple` | OAuth | KEEP |
| `material_ui` | Widgets Material | KEEP (evaluar si aporta vs `material`) |
| `just_audio` / `audio_service` / `audio_session` | **Nuevos** — solo path local/autorizado | ADD (F1 foundation) |
| WebView / youtube_player_* | IFrame F5 | ADD en F5 (no este turno) |

---

## 4. Auth

- **Estados:** `loading | authenticated | guest | signedOut`.
- **Google:** `signInWithIdToken` cableado; OAuth GCP documentado (`docs/oauth-google-setup.md`).
- **Apple:** solo iOS.
- **Guest:** SharedPreferences.
- **Redirects:** go_router → `/auth` vs tabs.
- **Clasificación:** **KEEP**. No reescribir.

---

## 5. Capa música / APIs

| Componente | Rol | Clasificación |
|------------|-----|---------------|
| `DeezerClient` | Charts/covers/search metadata | KEEP → adapter `ArtworkProvider` / catalog |
| `YoutubeSearchService` | Invoke EF `youtube-search` | KEEP → adapter `SearchProvider` |
| `ResolvePlaybackService` | Match título+artista → videoId | KEEP (F5) |
| `HomeCatalogService` | Rails Home | KEEP |
| Track / PlayerStatus enums | Modelo cola + estados parciales | REFACTOR → alinear con `PlaybackState` unificado |

**Supabase EF:** key YouTube solo en secrets servidor. Rate limit en memoria. **KEEP / improve** (cuotas, observabilidad) — no reemplazar.

---

## 6. Home + shell

- Home: saludo ES, hero, rails, Top urbano; tap → `nowPlayingStubProvider`.
- Tabs: Inicio / **Buscar** / Biblioteca / Perfil.
- **Decisión navegación (esta reingeniería):** mantener tab **Buscar** (no renombrar a “Explorar” todavía). Explorar/charts pueden vivir *dentro* de Buscar o como sección Home. Documentado en `ARCHITECTURE.md`.

---

## 7. Backend Supabase

| Recurso | Estado | Acción |
|---------|--------|--------|
| Auth + profiles + RLS | Existe | KEEP |
| `mark_ad_watched` / ad-gate | Migración existe | KEEP infra; UI en F8 |
| playlists / favorites schema | Existe | KEEP; UI F7 |
| `youtube-search` EF | Existe | KEEP |
| Proyecto `dcbpqkabfkcodwakgykl` | Activo | KEEP |

---

## 8. Legal / capacidad (split crítico)

Ver detalle en `ARCHITECTURE.md`. Resumen:

| Path | Tecnología | Qué reproduce | Qué NO |
|------|------------|---------------|--------|
| **A — Catálogo streaming Melodix** | Data API + **IFrame oficial** | Vídeo YouTube visible | Extraer audio, player oculto, innertube |
| **B — Local / streams autorizados** | `just_audio` (+ `audio_service`/`audio_session`) | MP3/M4A/FLAC del dispositivo o URLs autorizadas | “Rip” de YouTube hacia just_audio |
| **C — Deezer** | HTTP público | Covers/charts/metadata | Audio full Deezer |

Meulify se presenta como *navegador* multi-web. Melodix **no** adopta ese modelo: APIs oficiales + IFrame + local.

---

## 9. Gaps vs Meulify 2.0 (alto nivel)

Ver `FEATURE_PARITY.md`. Bloques **fuera de este turno** (y muchos fuera de MVP TFG): Rooms, AI DJ, Recap/MeuliWind, karaoke, EQ DSP, crossfade dual, podcast/radio multi-fuente, mods de metadata, etc.

---

## 10. iOS

- Carpeta `ios/` presente en el proyecto Flutter.
- **Gap:** sin macOS/Xcode en el entorno de desarrollo Windows → no se valida build iOS aquí. Apple Sign-In ya gated por plataforma. Documentar en defensa TFG.

---

## 11. Riesgos

1. Working tree enorme (delete RN + untracked Flutter) — branch protege; falta commit limpio por fases.
2. Cuotas YouTube Data API.
3. Tentación de “Meulify parity” ilegal (scraping) — **bloqueada por constitución**.
4. Añadir `audio_service` sin IFrame aún puede confundir — documentar paths A/B claramente.
5. `.env` en assets Flutter — no commitear secretos; `.env.example` sí.
