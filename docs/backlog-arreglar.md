# Backlog — arreglar / mejorar (post-MVP)

Auditoría 2026-11-27 (actualizado tras **Rebuild R0–R6 DONE**).  
Plan F0–F8 = DONE · Rebuild UI Melodix-Web = DONE (`docs/rebuild-desde-web.md`).  
R6: `tsc` + Jest OK; checklist ampliado; falta **smoke humano en dispositivo**.

Estimaciones: **S** (~1–3 h) · **M** (~3–6 h) · **L** (~6–12 h).

---

## 1. Resumen ejecutivo

MVP + rebuild UI **cerrados en plan**: Auth/guest, gate 24 h, audio = IFrame YouTube, UI port Melodix-Web (shell/Home/Search/Library/Profile/player/Auth/Ad-gate), toggle portada↔vídeo, EF búsqueda, biblioteca RLS. Automatizado R6 OK.

Lo que queda es **smoke en dispositivo** + estabilidad percibida (P0): play + tabs + IFrame legal; guest search; tunnel iPhone / APK; marcar checklist. Sin audio-only oficial → IFrame ≥200×200 siempre visible.

---

## 2. Lista priorizada

### P0 — Roto / bloquea demo o defensa

| ID | Qué pasa | Por qué importa | Esf. | Zona probable |
|----|----------|-----------------|------|---------------|
| **P0-1** | Al reproducir desde Home/Buscar y volver a tabs, el **IFrame legal ≥200×200** queda en esquina sobre el contenido; puede tapar UI o “sentirse” como bug frente a “solo música”. | Usuario pidió UX música-first; sin pulir, la demo se ve rota aunque sea legal. | M | `components/player/YoutubePlayerHost.tsx`, `MiniPlayer.tsx`, `constants/layout.ts`, `app/player.tsx` |
| **P0-2** | **Tabs pill + mini** han cambiado varias veces; hay que **verificar en dispositivo** que no se solapan, no empujan layout, blur/safe-area OK, y que play al tocar hero/recientes/novedades abre `/player` de forma fiable (guest incluido). | Expectativa explícita: tabs flotantes estables + play al pinchar álbum/canción. | M | `MelodixTabBar.tsx`, `app/(tabs)/_layout.tsx`, `app/(tabs)/index.tsx`, `search.tsx`, `playerStore.ts` |
| **P0-3** | **Smoke QA sin recorrer** (`docs/qa-checklist.md` vacío). Buscar/player/gate/guest no validados en iPhone/Android real. | Defensa oral = demo en vivo; un fallo de key/cuota/autoplay se descubre tarde. | S–M | Checklist + dispositivo; logs EF `youtube-search` |
| **P0-4** | **iPhone no llega a Metro** (LAN aislada en Wi‑Fi aula). Intentos `start:tunnel` fallaron por `EADDRINUSE :8081` / procesos abortados. | Sin dispositivo, P0-2/P0-3 no se cierran. | S | Script `start:tunnel`, un solo Metro, `npx expo login` + Expo Go SDK 58 |
| **P0-5** | Build **EAS Android preview** en curso / por instalar; sin APK, la demo depende de Expo Go + red. | Plan B de defensa si la red del aula falla. | S (humano) | `eas.json`, `app.json`, Expo dashboard |

### P1 — UX importante (mejora clara sin cambiar arquitectura)

| ID | Qué pasa | Por qué importa | Esf. | Zona probable |
|----|----------|-----------------|------|---------------|
| **P1-1** | Home ya tiene hero/accesos/recientes/novedades, pero detalles vs captura: saludo sin nombre visible en el título, campana con badge “1” sin acción, FlatList horizontal dentro de ScrollView. | Cercanía al mock de marca; menos “prototipo”. | M | `app/(tabs)/index.tsx`, `constants/home-content.ts` |
| **P1-2** | Mini-player: solo play/pause + abrir full; **sin next/prev**; barra de progreso no seekable. | Expectativa play/skip rápido tipo streaming. | S | `MiniPlayer.tsx`, `PlayerControls.tsx`, `YoutubeEmbed.tsx` / store |
| **P1-3** | Portadas Deezer en Home/player; **resultados de Buscar** siguen con thumb YouTube. | Consistencia visual “plataforma de música”. | M | `lib/deezer.ts`, `search.tsx`, `SearchResultRow.tsx` |
| **P1-4** | En `/player`, el botón superior usa icono **info** para cerrar/volver (poco claro). | Fricción al salir del modal. | S | `app/player.tsx` |
| **P1-5** | Guest OK para buscar/reproducir; biblioteca pide login. Revisar copy/CTAs y que like desde player/search no confunda. | Flujo guest pedido por el usuario. | S | `SignInRequired.tsx`, `LikeButton.tsx`, `library/index.tsx`, `profile.tsx` |
| **P1-6** | Auth: Confirm email Dashboard / cuentas de demo no documentadas en un sitio único para defensa. | “¿Qué gmail pongo?” en demo. | S | `README.md` / checklist + Dashboard Auth |
| **P1-7** | Bundle **web** falla: falta `react-native-web-webview` (SSR/Metro web). | Solo importa si alguien abre `expo start --web`; MVP es nativo. | S | `package.json` o documentar web fuera de alcance |

### P2 — Nice-to-have / deuda

| ID | Qué pasa | Por qué importa | Esf. | Zona probable |
|----|----------|-----------------|------|---------------|
| **P2-1** | WARN `ImageBackground` deprecated (viene de dependencia, no del app). | Ruido en logs; futuro RN. | S | Dep `react-native-youtube-iframe` / wait upstream |
| **P2-2** | `npx expo install --check`: 2 paquetes desalineados. | Evitar sorpresas en EAS. | S | `package.json` |
| **P2-3** | Icono no cuadrado (doctor warning). | Cosmético store/splash. | S | `assets/images/icon.png` |
| **P2-4** | Notificaciones / ajustes reales (campana). | Mock captura; no MVP. | L | Nueva feature post-MVP |
| **P2-5** | Seek scrubber + cola UI visible + shuffle persistente. | Pulido player. | M | `player.tsx`, store |
| **P2-6** | Enriquecer novedades/Home con menos demos fijos / más API. | Contenido dinámico. | M | `home-content.ts`, búsqueda |
| **P2-7** | CI + Detox / E2E. | Fuera DoD F8. | L | post-MVP |
| **P2-8** | AdMob real, iOS store, NativeTabs BottomAccessory. | Explícito fuera de MVP. | L | post-MVP |

---

## 3. Orden propuesto por “partes”

Trabajar **una Parte completa** → smoke corto en dispositivo → siguiente.

### Parte 1 — Tabs / player / play taps estables *(código UI listo · smoke pendiente)*

- **Hecho (player visual):** `/player` cover-mode alineado a captura Apple Music (ambient blur + overlays Melodix, grabber, cover grande, heart/more, progress + REPRODUCIENDO, controles grandes, footer stubs) + pill portada/vídeo top-right; IFrame ≥200×200 legal.
- **Hecho (tabs + design system, 2026-11-27):** `MelodixTabBar` pill flotante glass (BlurView, borde sutil, activo = `accentMuted` + icono rojo + label blanco); `MiniPlayer` mismo gutter/glass/progress 2px rojo; tokens en `constants/theme.ts` + NativeWind (`glass`, `accentMuted`, `radii.dock`, `spacing.screenX`); componentes `Screen` / `SectionHeader` / `IconButton` / `EmptyState` / `Button` / `TextField`; pantallas Auth, Ad-gate, Home, Search, Library (+ detalle), Profile homogeneizadas. Identidad Melodix (rojo, no verde Spotify). Home Spotify-like de 2ª captura **no** implementado.
- **Pendiente:** **P0-1**, **P0-2** smoke en dispositivo (play/pause/next, solape mini↔tabs, safe-area).
- Objetivo cierre: pill transparente estable; tap Home/Buscar reproduce; full player OK; IFrame legal sin destrozar dock.
- Criterio de cierre: en dispositivo, flujo Inicio → play → mini → full → toggle portada/vídeo → back a tabs sin layout roto.


### Parte 2 — Conectividad + smoke defensa

- **P0-3**, **P0-4**, **P0-5**, **P1-6**.
- Objetivo: un Metro (LAN o tunnel), Expo Go iPhone/Android o APK preview; checklist QA marcado en lo crítico (auth/guest, gate, buscar, player, biblioteca).
- Criterio: checklist §§1–5 al menos parcialmente OK; APK o ruta tunnel documentada en MEMORY.

### Parte 3 — Home + mini-player UX

- **P1-1**, **P1-2**, **P1-4**.
- Objetivo: Home más fiel a captura; mini con skip; cierre claro del player.
- Criterio: captura side-by-side sin “campana mentira” o con CTA desactivado consciente; next desde mini.

### Parte 4 — Guest / biblioteca / Buscar visual

- **P1-3**, **P1-5** (+ re-smoke Buscar guest).
- Objetivo: covers Deezer también en resultados; CTAs login claros; guest no “roto” al dar like.
- Criterio: guest busca + play; like → login; usuario logueado ve thumbs más “álbum”.

### Parte 5 — Deuda y extras

- **P1-7**, **P2-*** según tiempo antes de defensa.
- Objetivo: logs limpios, deps alineadas, icono; web opcional.
- Criterio: sin warnings bloqueantes en Metro nativo; web documentado o arreglado.

---

## 4. Qué NO vamos a hacer

Límites legales / alcance (alineado a `AGENTS.md` y `MEMORY.md`):

- **No** scraping / innertube / yt-dlp / wrappers no oficiales de YouTube Music.
- **No** audio-only oficial de YouTube (no existe para terceros) ni ocultar el IFrame con opacity/1px/off-screen.
- **No** descargar audio full de Deezer (solo covers / metadata / preview 30 s opcional).
- **No** meter `YOUTUBE_API_KEY` ni `service_role` en el cliente o en git.
- **No** AdMob real, publicación iOS App Store, ni reescribir PDF/PPTX (solo `docs/anteproyecto-cambios.md`).
- **No** abrir features post-MVP (notificaciones push, CI E2E, NativeTabs) mientras queden P0 abiertos.

---

## 5. Hallazgos de terminales (referencia)

| Fuente | Hecho |
|--------|--------|
| Metro `:8082` (`npx expo start`) | `iOS Bundled` OK; WARN `ImageBackground` deprecated (dep). |
| Web / SSR | Falla: `Unable to resolve "react-native-web-webview"`. |
| `npm run start:tunnel` | Varios fallos `EADDRINUSE :::8081` o procesos abortados; un intento llegó a URL tunnel y se cortó. |
| iPhone | `.expo/devices.json` vacío históricamente → no llega al packager en LAN aula. |

---

## 6. Cómo usar este backlog

1. Tras rebuild: **smoke humano** primero (P0-3 / Parte 2 parcial) con `docs/qa-checklist.md`.
2. Luego Parte 1 restante (P0-1/P0-2 layout en dispositivo) si hace falta.
3. Implementar solo los IDs de una Parte a la vez.
4. Actualizar `MEMORY.md` al cerrar cada Parte.
|
---

*Post-F8 + post-rebuild R6. Actualizar al cerrar cada Parte.*
