# Rebuild UI desde Melodix-Web → Expo RN

**Fecha:** 2026-11-27  
**Decisión usuario:** reemplazar la UI RN que no convence; portar **todo lo posible** de [Melodix-Web](https://github.com/ivanmarrtin27/Melodix-Web) a Expo RN de forma funcional y homogénea; **conservar** infra (Supabase, auth, guest, ad-gate, youtube-search, player IFrame legal, playlists/favorites); **obligatorio** el toggle portada ↔ vídeo en el full player; **prohibido** yt-dlp / extracción de streams.  
**Destino:** Melodix-App-v0.1  
**Acento:** `#e11d2e` (web `--accent-color`)  
**Plan MVP histórico:** `docs/plan-fases.md` (F0–F8 DONE). Este doc es el **plan de rebuild UI** (**R0–R6 DONE** — cerrado).

Referencia previa (análisis parcial): `docs/port-melodix-web.md` — supersedida por este rebuild como fuente de seguimiento.

---

## Conservar vs tirar

### Conservar (infra / lógica)

| Área | Rutas |
|------|--------|
| Scaffold Expo + TS + NativeWind base | `app/`, `package.json`, `babel`, `metro`, `global.css` |
| Tokens base + tipografía Outfit | `constants/theme.ts`, `tailwind.config.js` (se reajustan al web) |
| Supabase client + Auth + guest | `lib/supabase.ts`, `contexts/AuthContext.tsx`, `lib/guest-storage.ts`, `(auth)/` |
| Ad-gate 24 h + RPC | `lib/ad-gate.ts`, `(ad-gate)/`, migraciones `profiles` / `ad_gate_rpc` |
| Edge Function + cliente búsqueda | `supabase/functions/youtube-search/`, `lib/youtube-search.ts` |
| Player store + cola + IFrame host | `stores/playerStore.ts`, `lib/player-queue.ts`, `YoutubePlayerHost`, `YoutubeEmbed` |
| **Toggle `visualMode` cover\|video** | `VisualModePill`, store `visualMode` — **no eliminar**; pulir en R4 |
| Library schema + libs + store | migraciones playlists/favorites, `lib/library.ts`, `stores/libraryStore.ts` |
| Docs útiles | `constitution.md`, `anteproyecto-cambios.md`, `qa-checklist.md`, specs |

### Reemplazar / re-skin (UI)

| Área | Acción |
|------|--------|
| Tab bar + mini + padding dock | **R1** — clonar visual web (`BottomNav` + `MiniPlayer` + `--dock-*`) |
| Home | **R2** — portar composición web (header/hero/grids); datos vía Deezer público + demos YT (sin FastAPI web) |
| Search / Library / Profile | **R3** — UI web + hooks/libs existentes |
| Full player chrome | **R4** — look web + **toggle portada/vídeo obligatorio** + IFrame ≥200×200 |
| Auth / Ad-gate pantallas | **R5** — estilo web homogéneo (sin portar ads/auth legacy web) |
| Componentes UI huérfanos tras replace | borrar solo si dejan de importarse |

### 🚫 No portar

- `apps/web/src/audio/streamFallbackPlayer.js`
- Endpoints FastAPI de stream / yt-dlp / YoutubeDL
- Cualquier audio-only ocultando IFrame (`opacity` / `1px` / off-screen)
- Auth/ads legacy del web (RN ya tiene Supabase + gate simulado)
- Morph mini→full obligatorio (opcional post-R4; no bloquea)

---

## Inventario web (R0) — mapa

### Shell / chrome

| Web | Rol | Destino RN |
|-----|-----|------------|
| `styles/tokens.css` | `--accent-color`, bg, `--dock-*` | `constants/theme.ts` + `constants/layout.ts` + Tailwind |
| `styles/shell.css` | pill, indicator, mini card, `pb-dock*` | `MelodixTabBar`, `MiniPlayer`, `Screen` / `tabSceneBottomInset` |
| `layout/AppLayout.jsx` | main + dock + mini + morph | `(tabs)/_layout` + root host |
| `layout/BottomNav.jsx` | 4 tabs + indicator | `MelodixTabBar` |
| `layout/MiniPlayer.jsx` | progress + cover + play + expand | `MiniPlayer` |

### Pantallas

| Web page | Tabs RN | Fase UI |
|----------|---------|---------|
| `Home.jsx` + `components/home/*` | `(tabs)/index` | R2 |
| `Search.jsx` + search components | `(tabs)/search` | R3 |
| `Library.jsx` + playlist detail | `(tabs)/library/*` | R3 |
| `User.jsx` / Settings (parcial) | `(tabs)/profile` | R3 / R5 |
| `FullPlayer` + player CSS | `app/player.tsx` | R4 |
| Auth / ads legacy | `(auth)`, `(ad-gate)` | R5 (estilo solo) |

### Tokens extraídos (fuente de verdad visual)

```
--accent-color: #e11d2e
--bg-primary: #0a0a0a
--bg-secondary: #121212
--bg-card: #181818
--text-primary: #ffffff
--text-secondary: #b3b3b3
--border-color: rgba(255,255,255,0.1)
dock: #1a1a1a · radius pill 9999 · mini radius 14
--dock-nav-block: 3.25rem (~52)
--dock-mini-block: 3.35rem (~54)
--dock-gap: 0.3rem (~5)
--dock-bottom-inset: 0.75rem (12)
gutter horizontal: 1rem (16)
max-width dock: 28rem (448) centrado
```

### Tipografía

Web: sans sistema. RN: **Outfit** (mantener; no copiar stack web).

---

## Fases R0–R6

| Fase | Nombre | Est. | Estado | DoD corto |
|------|--------|------|--------|-----------|
| **R0** | Inventario web + mapa + tokens | S | **DONE** | Doc + tokens alineados; mapa pantallas; exclusiones 🚫 claras |
| **R1** | Shell: tabs + mini + layout | M | **DONE** | Pill + indicator + mini + safe padding ≈ web; `tsc` OK; sin tocar core player/auth |
| **R2** | Home completo web→RN | L | **DONE** | Header/hero/accesos/recientes/novedades/artistas/top; Deezer covers; play → cola+`/player` |
| **R3** | Search + Library + Profile | L | **DONE** | UI web + EF búsqueda + library libs; guest CTA intacto |
| **R4** | Full player + toggle cover/video | M | **DONE** | Chrome web-like; **toggle obligatorio**; IFrame legal ≥200×200 siempre visible |
| **R5** | Auth/Ad-gate polish + homogéneo | M | **DONE** | Pantallas al estilo web; mismos flujos Supabase/gate |
| **R6** | QA / typecheck / smoke | S | **DONE** | `tsc` + `npm test` + smoke checklist; MEMORY al día; rebuild cerrado |

Trabajar **una fase a la vez**. Al cerrar → DoD → `MEMORY.md`.

---

## R0 — Inventario · DONE

**Hecho**

- Clone temporal Melodix-Web inspeccionado (`apps/web/src`: layout, home, styles, audio).
- Mapa pantallas / shell / tokens arriba.
- Exclusiones yt-dlp / stream documentadas.
- Tokens RN sincronizados con acento `#e11d2e` y dock web.

**DoD**

- [x] Inventario en este doc
- [x] Conservar vs tirar explícito
- [x] Fases R1–R6 con DoD

---

## R1 — Shell · DONE

**Objetivo:** chrome inferior idéntico en espíritu al web (pill 4 tabs + indicator sliding + mini encima + padding de escena).

**Hecho**

- `MelodixTabBar`: pill `#1a1a1a`, border 6% white, shadow, indicator Reanimated, icono activo accent + label blanco, max-width 448.
- `MiniPlayer`: card radius 14, progress 2px accent, cover 40, play circular accent, chevron expand; enter motion.
- `constants/layout.ts` + `Screen` / `tabSceneBottomInset` ↔ `--dock-*` / `.pb-dock*`.
- IFrame **no** en el dock (sigue en `YoutubePlayerHost`).

**DoD**

- [x] Tabs + mini visualmente alineados al web
- [x] Safe area + inset de scroll correcto con/sin cola
- [x] Core supabase/auth/player intacto
- [x] `npx tsc --noEmit` OK

**Fuera de R1:** rewrite Home/Search/Library/player full (R2–R4).

---

## R2 — Home · DONE

**Objetivo:** composición fiel a `pages/Home.jsx` + `components/home/*` sin FastAPI/yt-dlp.

**Hecho**

- Header (avatar initials, saludo, notif/ajustes) + hero carousel paging + dots accent.
- Acceso rápido (Me gusta / En bucle / Mix) + Recientes + Novedades (covers Deezer).
- **Artistas** (chart Deezer + seed fallback) y **Top canciones** (chart o demos).
- Play → `searchYoutube` / demos → cola + `/player` (IFrame legal). Componentes en `components/home/*`.
- `lib/deezer.ts`: `fetchChartArtists` / `fetchChartTracks` / `searchDeezerArtist`.

**DoD**

- [x] Header/hero/accesos/recientes/novedades/artistas/top
- [x] Deezer covers; sin stream
- [x] Play abre cola + `/player`
- [x] `npx tsc --noEmit` OK
- [x] Shell R1 intacto; toggle player intacto (R4)

**Siguiente:** R3 Search + Library + Profile.

---

## R3 — Search + Library + Profile · DONE

**Objetivo:** look/estructura web en Buscar, Biblioteca y Perfil; cablear EF YouTube + library/Supabase + Auth guest.

**Hecho**

- **Search:** título + shell barra (card → pill con back), historial al foco (`searchHistoryStore` AsyncStorage), grid géneros idle → búsqueda YT, chip «Música» + hits estilo web; `searchYoutube` / EF; like + overflow playlist.
- **Library:** «Tu biblioteca» + FAB +, Me gusta con `LikedPlaylistCover`, filas playlist card `#181818`, long-press renombrar, tip colaboración; guest → `SignInRequired`; detalle favoritos/playlist con header cover + pills Reproducir/Aleatorio.
- **Profile:** hero avatar (cuenta / invitado), card gate 24 h, atajos Biblioteca/Buscar, CTAs login/registro/salir vía AuthContext.
- Shell R1 + Home R2 + toggle player intactos. Sin yt-dlp.

**DoD**

- [x] Search / Library / Profile alineados al web
- [x] EF búsqueda + library libs + guest CTA
- [x] `npx tsc --noEmit` OK
- [x] Sin clones temp leftover

**Siguiente:** R4 (cerrada abajo).

---

## R4 — Full player + toggle · DONE

**Objetivo:** chrome full player estilo Melodix-Web; **toggle portada↔vídeo** obligatorio; IFrame YouTube legal ≥200×200 siempre visible (nunca opacity 0 / 1px / off-screen).

**Hecho**

- `/player`: ambient dual-blur + degradados, cover grande (~30px radius), meta + glass heart/more, progress + badge REPRODUCIENDO, controles, footer stubs.
- **Toggle** `VisualModePill` top-right: portada (cover dominante + IFrame secundario ≥200) ↔ vídeo (IFrame grande).
- Geometría compartida `lib/player-layout.ts` entre chrome y `YoutubePlayerHost`.
- Audio = IFrame oficial; Deezer solo enrich de portada. Shell R1 + pantallas R2/R3 intactos.

**DoD**

- [x] Chrome web-like (ambient / cover / progress / controles)
- [x] Toggle portada↔vídeo obligatorio y usable
- [x] IFrame ≥200×200 siempre visible (cover secundario / video primario)
- [x] Sin yt-dlp / opacity hide
- [x] `npx tsc --noEmit` OK
- [x] Sin clones temp leftover

**Siguiente:** R5 (cerrada abajo).

---

## R5 — Auth / Ad-gate polish · DONE

**Objetivo:** login/register + guest + ad-gate 24 h visualmente homogéneos con Melodix-Web (tokens `#e11d2e`, cards, tipografía Outfit); conservar flujos Supabase + guest + RPC / timestamp local.

**Hecho**

- **Auth:** `AuthShell` (ambient accent + glass card), `AuthTabs` segmentados login/registro, campos `tone="auth"`, CTA pill accent con ink oscuro, guest secondary; mismos `signIn` / `signUp` / `enterGuestMode`.
- **Ad-gate:** card estilo `.ad-gate-card` (icono accent, pills stats, sim + progress, CTA pill); mismos `markAdWatched` / guard 24 h.
- `Button` / `TextField` alineados al web (pill primary + focus accent). Shell R1–R4 intactos. Sin yt-dlp.

**DoD**

- [x] Auth + ad-gate visualmente alineados al web
- [x] Flujos Supabase / guest / RPC / guest local intactos
- [x] `npx tsc --noEmit` OK
- [x] Sin clones temp leftover
- [x] Docs + MEMORY al día

**Siguiente:** R6 (cerrada abajo).

---

## R6 — QA / typecheck / smoke · DONE

**Objetivo:** cerrar rebuild UI con verificación automática + checklist de smoke actualizado; sin clones temp leftover.

**Hecho**

- `npm run typecheck` OK (`tsc --noEmit`).
- `npm test` OK — 2 suites / 12 tests (`ad-gate` + `player-queue`).
- Sin `.tmp-melodix-web` ni clones temp; `.gitignore` cubre `.tmp-melodix-web/`, `.tmp-melodix-*/`, `.tmp-*-web/`.
- `docs/qa-checklist.md` ampliado: shell web, guest search, toggle portada/vídeo, IFrame legal.
- MEMORY + backlog al día; **rebuild R0–R6 cerrado**.

**DoD**

- [x] `tsc` + `npm test` OK
- [x] Sin clones temp leftover; gitignore OK
- [x] Checklist smoke alineado al rebuild
- [x] R6 DONE + rebuild cerrado en docs/MEMORY

**Smoke manual (humano, dispositivo):** ver §«Cómo probar» abajo y `docs/qa-checklist.md`.

---

## Rebuild cerrado — estado global

| Capa | Estado |
|------|--------|
| **Audio** | YouTube IFrame oficial (`react-native-youtube-iframe`); nunca yt-dlp / opacity hide |
| **UI** | Port visual desde Melodix-Web (shell, Home, Search, Library, Profile, player, Auth, Ad-gate) |
| **Toggle** | `visualMode` cover\|video conservado y obligatorio en `/player` |
| **Infra** | Supabase Auth/guest, gate 24 h, EF `youtube-search`, playlists/favorites — intacta |

---

## Cómo probar (smoke dispositivo)

```bash
npx expo start
# o: npx expo start --android / --ios
# iPhone Wi‑Fi aislado: npm run start:tunnel (tras npx expo login)
npm run typecheck
npm test
```

En dispositivo/emulador (marcar en `docs/qa-checklist.md`):

1. Login / registro / «Ingresar sin iniciar sesión» → auth web-like.
2. Pasar ad-gate (~20 s, sin saltar) → tabs.
3. Shell: pill 4 tabs + mini-player + safe padding (R1).
4. Home → play → `/player`; toggle **portada ↔ vídeo**; IFrame ≥200×200 visible.
5. Guest: Buscar OK (EF); like/playlists piden cuenta.
6. Library / Profile (R3) intactos.

---

## Notas de eficiencia

- Lógica pura ya separada (`lib/*`, stores) — UI solo consume.
- Listas: FlatList / virtualización (skills RN).
- Imágenes: `expo-image`.
- Pressable (no Touchable*).
- Una composición / un job por sección al portar pantallas (evitar dashboard clutter).
