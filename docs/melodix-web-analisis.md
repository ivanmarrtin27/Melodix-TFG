# Análisis Melodix-Web (referencia UX)

**Repo:** https://github.com/ivanmarrtin27/Melodix-Web  
**Fecha análisis:** 2026-11-27  
**Propósito:** referencia de UX/flujos para el cliente **Flutter**. No es spec ejecutable.  
**Nota:** el prototipo Expo/RN fue eliminado (reset 2026-11-28). **Prohibido** portar yt-dlp / stream fallback del web.

---

## 1. Arquitectura / stack

Monorepo npm workspaces:

| Pieza | Stack |
|-------|--------|
| `apps/web` | React 19 + Vite 8 + React Router 7 + Tailwind 4 + Zustand + PWA + Capacitor 8 (Android) |
| `server/` | FastAPI (Python): resolve YouTube, proxy Deezer/charts, **yt-dlp stream fallback** |
| `packages/shared` | Helpers de dominio (shuffle, coverArt, searchRank, playbackMode, accentColors…) |

**Frontend clave**

- Rutas lazy en `App.jsx` dentro de `AppLayout` (shell + outlet).
- Estado: `playerStore`, `libraryStore`, `searchStore`, `userStore`, `statsStore`, `visualizerStore`.
- Catálogo: Deezer (+ Last.fm / lyrics / recommendations) vía servicios cliente y/o API.
- Reproducción principal: **IFrame Player YouTube** (`audio/iframePlayer.js` + `public/embed-host.html`). Un solo iframe vivo.
- Fallback servidor: **yt-dlp** en `server/main.py` (`/api/media/stream/{id}`) — no defendible en TFG / ToS.

**Branding**

- Acento: `--accent-color: #e11d2e`
- Fondo: `--bg-primary: #0a0a0a`, secundario `#121212`, card `#181818`
- Dock chrome: `#1a1a1a`
- Logo: `apps/web/public/logo.png`
- Iconos UI: **lucide-react** (Home, Search, Library, User en tabs)

**Auth web**

- Perfil/settings locales (`userStore` persistido). Sync Supabase opcional en settings; **no** hay flujo auth completo tipo RN (guest + gate).

---

## 2. Pantallas y flujos

### Tabs principales (`BottomNav`)

| Ruta | Label | Contenido |
|------|-------|-----------|
| `/home` | Inicio | Hero featured, recientes, novedades, artistas, top, recomendaciones |
| `/search` | Buscar | Query, historial, géneros, resultados (tracks/álbumes/artistas) |
| `/library` | Biblioteca | Favoritos, playlists, recientes, import, followed |
| `/user` | Perfil | Stats / ajustes de usuario (UI en reconstrucción en web) |

### Detalle / overlays (mismas rutas, no tabs)

- `/library/:id` — playlist  
- `/album/:id`, `/artist/:id`, `/genre/:id`  
- `/settings` — tema, acento, EQ, idioma, sync (oculta bottom nav)

### Reproductor

1. **Mini-player** flotante encima del nav (cuando hay `currentTrack`).  
2. Tap → **Full player** vía `PlayerMorphShell` (morph desde rect del mini).  
3. Sheets: cola, similares, añadir a playlist, opciones, letras.

### Flujo play (resumen)

1. UI llama `playTrack` / `playQueue` (Zustand).  
2. Resolve mediaId YouTube (API + match).  
3. Prefetch opcional.  
4. Carga en iframe host (Demus bridge).  
5. Si falla: path `streamFallback` (yt-dlp) — **no portar**.

---

## 3. Animaciones

**No Framer Motion / Reanimated.** Casi todo es CSS + APIs web.

| Dónde | Mecánica |
|-------|----------|
| **Tabs indicator** | `.bottom-nav-indicator` — `translateX` según `--nav-active-index`, `transition` 0.34s cubic-bezier |
| **Tab press** | `scale(0.96)` active; icono activo `scale(1.04)` + color accent |
| **Dock enter** | Keyframes `dock-nav-rise` / `dock-mini-rise` al aparecer mini |
| **Cambio de tab** | `AnimatedTabOutlet` remount + clase fade (`tab-page-enter-fade`) |
| **Mini → full** | `PlayerMorphShell` + `playerMorph.js`: transform/opacity CSS (~680 ms open / ~900 ms close); drag dismiss |
| **View Transitions** | `document.startViewTransition` en `playerTransition.js` (si el browser lo soporta) |
| **Listas / search** | Transiciones cortas hover/press (0.15–0.22s) en CSS de página |
| **Splash** | `AppSplash` + CSS `splash.css` |
| **Reduced motion** | Media queries que simplifican a fade |

Para RN: equivalente natural = **Reanimated** (indicator + morph) + Gesture Handler (dismiss). En UI-1 shell **no** hace falta portar motion todavía.

---

## 4. Funcionalidades (mapa)

| Área | Web | Notas |
|------|-----|-------|
| Auth cloud | Parcial / settings sync | RN ya tiene Supabase + guest + ad-gate |
| Home curada | Sí (Deezer panorama + reco) | Portar UX/secciones, no el HTML |
| Búsqueda | Sí (catálogo + rank) | RN: Edge Function YouTube Data API |
| Biblioteca | Favoritos, playlists, import | RN: schema + libs ya listos |
| Player IFrame | Sí (oficial) | RN: `YoutubePlayerHost` / Embed |
| Mini + full morph | Sí | Portar más adelante |
| Cola / shuffle / modes | Sí | Lógica Zustand + shared |
| Letras / EQ / visualizer | Sí (web) | Fuera de MVP RN o fase tardía |
| Charts / genre / artist / album | Sí | Portar con APIs legales |
| i18n | Sí (varios idiomas) | RN MVP: español |
| PWA / Capacitor | Sí | No aplica a Expo Go |
| **yt-dlp / stream proxy** | Sí en server | **🚫 no portar** |

---

## 5. Qué portamos a RN vs qué NO

### Portar (referencia UX / producto)

- Identidad: negro + acento `#e11d2e`, tipografía limpia, logo.
- IA de navegación: 4 tabs Inicio / Buscar / Biblioteca / Perfil + iconos outline tipo lucide.
- Dock flotante (pill + indicator) como meta visual — en capas posteriores.
- Mini-player + full player (con IFrame visible ≥200×200).
- Home por bloques (hero, recientes, listas) cuando el usuario lo pida.
- Search / Library / Profile alineados al web, adaptados a Expo Router.
- Cola, favoritos, playlists (infra RN ya existe).

### NO portar

| Prohibido | Por qué |
|-----------|---------|
| **yt-dlp / `/api/media/stream` / streamFallback** | Viola ToS YouTube; riesgo académico/legal |
| Innertube / scrapers / audio-only oculto | Misma razón |
| FastAPI como backend canónico del TFG | RN usa Supabase + Edge Functions |
| Capacitor / PWA service worker | Stack Expo distinto |
| EQ WebAudio / visualizer DOM | Opcional futuro; no MVP |
| Auth “fake local” del web como única vía | RN ya tiene Supabase + guest real |
| Over-design / morph / sheets en el shell vacío | Reconstruir por capas con el usuario |

### Equivalencias stack

| Web | RN Melodix |
|-----|------------|
| Vite + React Router | Expo Router |
| CSS + Tailwind 4 | NativeWind 4 + `constants/theme.ts` |
| lucide-react | SF/Material via `expo-symbols` (o set propio) |
| iframe Demus | `react-native-youtube-iframe` + host único |
| FastAPI resolve | EF `youtube-search` + player store |
| yt-dlp stream | **nada** — solo IFrame oficial |

---

## 6. Implicación para el rebuild UI RN

Orden acordado tras EMPTY:

1. **UI-1 shell** — fondo negro, tabs con iconos, stubs de apartado, auth/gate coherentes. Sin mini-player, sin Home rico.  
2. Luego Home → Search → Library → Profile → Player, una capa cada vez.  
3. Animaciones del web (indicator, morph) solo cuando la capa correspondiente esté abierta.

Infra conservada en RN (Auth, gate, EF search, player store, library) no se toca en el shell.
