# Port visual Melodix-Web → Melodix RN

**Fecha:** 2026-11-27  
**Repo referencia:** [ivanmarrtin27/Melodix-Web](https://github.com/ivanmarrtin27/Melodix-Web) (clone temporal inspeccionado)  
**Destino:** Melodix-App-v0.1 (Expo SDK 58 + NativeWind)  
**Alcance de este doc:** análisis + plan corto + seguimiento de port visual.

---

## 1. Qué es Melodix-Web

Prototipo / boceto **PWA plenamente funcional** pensado como fuente de verdad de flujos, branding y UX antes del TFG en React Native. Stack: **React 19 + Vite + Tailwind CSS 4 + React Router + Zustand**, backend **FastAPI** (resolve/charts/catálogo), empaquetado Android vía **Capacitor 8**. No es vanilla JS: es React web con CSS modular (`styles/*.css`) + utilidades Tailwind. Incluye Home rico (Deezer/panorama), búsqueda, biblioteca, player full con morph mini→full, y shell flotante (pill tabs + mini).

---

## 2. Estructura clave (web)

```
Melodix-Web/
├── apps/web/src/
│   ├── pages/          # Home, Search, Library, User, Settings, Album/Artist/Genre/Playlist
│   ├── components/
│   │   ├── layout/     # AppLayout, BottomNav, MiniPlayer, FullPlayer, PlayerMorphShell
│   │   ├── home/       # HomeHeader, HomeHero, RecentlyPlayedGrid, FeaturedReleases…
│   │   ├── player/     # ProgressBar, PlaybackControls, QueueSheet…
│   │   ├── search/     # GenreGrid, SearchResults, SearchHistory
│   │   └── library/    # sheets/modales playlist
│   ├── styles/         # tokens, shell, home, search, player-*, splash…
│   ├── audio/          # iframePlayer (oficial) + streamFallbackPlayer (NO portar)
│   └── stores/         # playerStore, libraryStore, searchStore…
├── server/             # FastAPI — resolve + stream yt-dlp (NO portar stream)
└── packages/shared/
```

**Tabs:** Home · Search · Library · User (mismo set que el móvil).  
**Chrome persistente:** `BottomNav` (pill) + `MiniPlayer` (dock encima) en `AppLayout`.

---

## 3. Look UI — assets CSS a copiar como referencia

| Pieza | Fuente web | Tokens / clases relevantes |
|-------|------------|----------------------------|
| **Design tokens** | `styles/tokens.css` | `--accent-color: #e11d2e`, bg `#0a0a0a`, dock spacing (`--dock-nav-block` 3.25rem, mini 3.35rem, gap 0.3rem) |
| **Tab bar pill** | `styles/shell.css` + `BottomNav.jsx` | `.bottom-nav-float` / `.bottom-nav-pill` / `.bottom-nav-indicator` (sliding bubble 4 cols) — fondo `#1a1a1a`, border rgba white 6%, shadow; activo = icono accent + label blanco |
| **Mini-player** | `shell.css` + `MiniPlayer.jsx` | `.mini-player-dock` encima del nav; card radius 14px, progress 2px top, cover + meta + play + chevron |
| **Home** | `styles/home.css` + `components/home/*` | header avatar+saludo+bell/settings; filters pills; hero carousel; grids recientes/novedades/artistas/top |
| **Player full** | `player-morph.css`, `player-controls.css`, `FullPlayer.jsx` | morph mini→full, ambient, sheets (cola/lyrics) — port visual selectivo |

**Nota tipografía web:** sans del sistema / CSS vars. RN ya usa **Outfit** — mantener Outfit; no copiar stack web.

---

## 4. Comparación rápida con Melodix-App-v0.1

| Área | Web (referencia) | RN (actual) | Gap |
|------|------------------|-------------|-----|
| Tabs | Pill `#1a1a1a` + **indicator deslizante** CSS | **DONE** `MelodixTabBar`: pill dock + indicator Reanimated `translateX` | — |
| Mini | Progress top, cover, play, expand; morph a full | **DONE** `MiniPlayer` dock `#1a1a1a`, radius 14, progress 2px, play negro | next/prev (backlog); morph opcional |
| Home | Header + filtros + hero + recientes + novedades + artistas + top + reco | **DONE** header/hero/accesos/recientes/novedades densos (`home.css`) | filtros 1-pill omitidos; artistas/top/reco → siguiente paso |
| Player | Morph + sheets ricos | `/player` cover\|video + IFrame legal | Ya cerca Parte 1; no rehacer desde web |
| Auth / gate | Legacy / ads CSS | Supabase + gate 24 h | **No portar** auth/ads web |
| Catálogo | Deezer + FastAPI resolve | Data API YT (EF) + Deezer covers | Mantener arquitectura móvil |
| Repro | IFrame oficial **+ fallback stream yt-dlp** | Solo IFrame (`react-native-youtube-iframe`) | **Prohibido** portar stream/yt-dlp |

### 🚫 No portar (ToS / no defendible)

- `server` endpoints `/api/media/stream`, yt-dlp / YoutubeDL  
- `apps/web/src/audio/streamFallbackPlayer.js`  
- Cualquier “audio-only” ocultando el IFrame  

**Sí mantener en RN:** Data API (búsqueda) + IFrame Player oficial visible ≥200×200 (como ya está en `YoutubePlayerHost`).

---

## 5. Plan de port (solo visual / UX shell)

Trabajar **por capas**, reusando componentes RN existentes; mapear CSS → tokens NativeWind / `constants/theme.ts` / StyleSheet. Sin reescribir pantallas enteras desde JSX web.

### Orden recomendado

1. **Tabs + Mini (shell)** — máxima dolor percibida  
   - Alinear `MelodixTabBar` al pill web: fondo, border, shadow, **indicator sliding** (Reanimated translateX por índice).  
   - Alinear `MiniPlayer` a `.mini-player-card` (radius ~14–18, progress top accent, tipografía meta).  
   - Unificar gutter/gap con `FLOATING_DOCK_*` ↔ `--dock-*`.  
   - **Acento unificado a web `#e11d2e`** en `constants/theme.ts` + `tailwind.config.js` (antes logo `#C41E20`).  

2. **Home** — **DONE (2026-11-27)**  
   - Header (avatar ring, eyebrow, saludo), hero carousel, acceso rápido, recientes, novedades.  
   - Datos: demos + Deezer covers + YT search; **sin** FastAPI web.  
   - Filtro “Música” del web omitido (1 pill inútil).  

3. **Search / Library polish** (siguiente)  
   - Tipografía filas, empty states, genre grid visual si cabe sin nuevas deps.  

4. **Full player detalles** (selectivo)  
   - Solo lo que aún no esté en Parte 1 (grabber, chips); **sin** morph obligatorio ni lyrics/stream.  

### Criterios DoD por paso

- Visual cercano a captura/web en dispositivo (no solo web preview).  
- Sin deps nuevas sin aprobación.  
- Sin scraping / stream YT.  
- `npm run typecheck` OK.  
- Actualizar MEMORY al cerrar cada paso.

---

## 6. Estado del port

| Paso | Estado |
|------|--------|
| Tabs + Mini + Home (shell densidades) | **DONE** 2026-11-27 — `tsc` OK |
| Search / Library polish | Pendiente |
| Player selectivo | Pendiente |

**Smoke dispositivo** aún pendiente (`docs/qa-checklist.md`).
