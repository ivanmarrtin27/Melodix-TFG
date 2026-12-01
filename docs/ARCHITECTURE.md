# ARCHITECTURE — Melodix (post-reingeniería foundation)

**Actualizado:** 2026-11-30  
**Cliente:** Flutter 3.x · Riverpod · go_router · supabase_flutter  
**Backend:** Supabase (Auth, Postgres, RLS, Edge Functions)

---

## 1. Vista de capas

```
┌─────────────────────────────────────────────┐
│ UI (features/*/…_screen.dart, widgets)      │
├─────────────────────────────────────────────┤
│ Application state (Riverpod notifiers)      │
│  AuthController · PlaybackController · …    │
├─────────────────────────────────────────────┤
│ Domain interfaces (core/media, core/audio)  │
│  MediaProvider · SearchProvider ·           │
│  PlaybackProvider · ArtworkProvider         │
├─────────────────────────────────────────────┤
│ Adapters (features/music + core/media)      │
│  Deezer* · YoutubeSearch* · LocalFileStub   │
├─────────────────────────────────────────────┤
│ External                                     │
│  Supabase · YouTube Data API (server) ·     │
│  Deezer HTTP · (IFrame WebView F5) ·        │
│  just_audio (local path B)                   │
└─────────────────────────────────────────────┘
```

---

## 2. Estructura de carpetas (objetivo adaptado)

```
melodix_flutter/lib/
├── main.dart
├── app.dart
├── core/
│   ├── env.dart
│   ├── supabase_bootstrap.dart
│   ├── errors.dart
│   ├── theme/          # re-export / ThemeMode API
│   ├── media/          # interfaces + adapters thin
│   └── audio/          # PlaybackState, PlaybackController
├── theme/              # MelodixColors, buildMelodixTheme (existente)
├── router/
└── features/
    ├── auth/
    ├── home/
    ├── music/          # clientes Deezer/YT/resolve (KEEP)
    ├── search/
    ├── library/
    ├── profile/
    ├── shell/
    └── player/         # F5 IFrame: queue, bridge youtube_player, mini/full UI
```

### Paquete IFrame (decisión F5)

| Opción | Veredicto |
|--------|-----------|
| `youtube_player_iframe` | Deprecado (pub.dev 6.0.4); sucesor oficial del mismo autor |
| **`youtube_player` ^4.0.3** | **Elegido** — IFrame Player API oficial, Dart 3.14+/Flutter 3.50+, sin scraping; `appId` para identidad de cliente |
| WebView manual / inappwebview | Más boilerplate; mismo ToS, menos API tipada |

Sesión: un solo `YoutubePlayerController` en `youtubeIframeBridgeProvider` (shell); mini XOR full montan el widget para no duplicar IFrames.

---

## 3. Design system

| Token | Valor | Uso |
|-------|-------|-----|
| Background | `#0A0A0A` | Scaffold |
| Surface / elevated / dock | `#121212` / `#181818` / `#1A1A1A` | Cards / mini / nav |
| Accent | `#E11D2E` | CTAs, selección |
| Text / muted | blanco / `#B3B3B3` | Tipografía |

**ThemeMode API:** `MelodixThemeMode { dark, light, amoled }` — dark implementado; light/AMOLED stub (misma paleta dark por ahora o variantes mínimas).

---

## 4. Navegación

Tabs actuales (decisión **KEEP Buscar**):

| Index | Ruta | Pantalla |
|-------|------|----------|
| 0 | `/home` | Home F4 |
| 1 | `/search` | Search F6 (EF + historial) |
| 2 | `/library` | Library F7 (favoritos + playlists) |
| 3 | `/profile` | Perfil + logout |

Auth: `/auth` fuera del shell. Redirects según `AuthStatus`.

---

## 5. Media capability model

```dart
abstract class MediaProvider {
  String get id;
  Set<MediaCapability> get capabilities;
}

enum MediaCapability { search, catalog, artwork, playbackLocal, playbackIframe }
```

| Provider | Capabilities | Backend |
|----------|--------------|---------|
| `DeezerCatalogProvider` | catalog, artwork, search(metadata) | Deezer HTTP |
| `YoutubeSearchProvider` | search → videoId | EF youtube-search |
| `YoutubeIframePlaybackProvider` | playbackIframe | IFrame (F5) |
| `LocalFileMediaProvider` | playbackLocal (+ list stub) | just_audio (futuro) |

---

## 6. Playback architecture

### State machine

```
Idle → Loading → Buffering → Ready → Playing ⇄ Paused → Completed
                ↘ Error ← (desde Loading/Buffering/Playing)
```

`PlaybackController` (Riverpod) posee:

- `PlaybackState` (enum arriba)
- `NowPlayingMedia?` (title, artist, artworkUrl, sourceId, backend)
- `PlaybackBackend { none, youtubeIframe, localAudio }`
- Acciones: `select`, `play`, `pause`, `stop`, `clear` (stubs hasta F5 / local)

### Dual path (legal)

| Backend | Motor | Cuándo |
|---------|-------|--------|
| `youtubeIframe` | IFrame Player oficial (visible) | Catálogo Melodix streaming |
| `localAudio` | `just_audio` (+ session/service) | Archivos usuario / URL autorizada |

**Prohibido:** alimentar `just_audio` con streams obtenidos por scraping/innertube/yt-dlp de YouTube.

### Bridge UI

`nowPlayingStubProvider` sigue como fachada de chrome; Home llama `PlayerQueueController.playCatalogItems` → resolve → IFrame. `PlaybackController` recibe estados reales vía `reportExternalState` / `progress`.

---

## 7. Backend Supabase

- Auth JWT / anon para guests.
- EF `youtube-search`: key solo en secrets; rate limit.
- Tablas: profiles, playlists, favorites, ad-gate RPC.
- Cliente Flutter: **solo** publishable/anon en `.env`.

---

## 8. iOS gaps

- Proyecto `ios/` generado por Flutter existe.
- Sin macOS/Xcode en el entorno Windows del desarrollador → no CI iOS aquí.
- Sign in with Apple ya condicionado a iOS.
- Background audio / Control Center para path B requerirá configuración Info.plist en fase iOS.

---

## 9. Seguridad

- Nunca `service_role` ni `YOUTUBE_API_KEY` en git/cliente.
- RLS en tablas de usuario.
- Player YouTube visible (ToS embed).
