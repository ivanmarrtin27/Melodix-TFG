# Plan maestro por fases — Melodix

Trabajo en **modo plan**: una fase por vez. Al cerrar → DoD → `MEMORY.md` → siguiente fase.

Estimaciones: **S** (~2–4 h) · **M** (~4–8 h) · **L** (~8–16 h). Relativas; no son plazos fijos.

> **Plan UI activo (post-MVP):** rebuild desde Melodix-Web — fases **R0–R6** en [`docs/rebuild-desde-web.md`](./rebuild-desde-web.md). F0–F8 abajo quedan como historial del MVP (infra). No abrir R\* y features nuevas a la vez.

**Cambio vs plan 0–8 anterior:** se fusionan scaffold + design system (antes F1+F2) en **F1**; el resto se renumera 2→9. Player y búsqueda **no** se fusionan (riesgos distintos). Justificación al final.

---

## Mapa rápido

| Fase | Nombre | Est. | Estado | Depende de |
|------|--------|------|--------|------------|
| 0 | Gobernanza y docs | S | **DONE** | — |
| 1 | Scaffold + design system | M | **DONE** | 0 |
| 2 | Auth + schema + RLS | M | **DONE** | 1 |
| 3 | Gate anuncio 24 h | M | **DONE** | 2 |
| 4 | Player IFrame + cola | L | **DONE** | 1 (ideal 2–3) |
| 5 | Búsqueda (Edge Function) | M | **DONE*** | 2, 4 |
| 6 | Playlists + favoritos | M | **DONE** | 2, 5 |
| 7 | Home / perfil / motion | M | **DONE** | 3–6 |
| 8 | QA, EAS, defensa | M | **DONE** | 7 |

> Numeración alineada a F0–F8 del mapa; la idea “F9” del brief queda cubierta como **F8** (hardening). No hay fase 9 separada: menos fragmentación sin perder entregables.

---

## Fase 0 — Gobernanza y docs · **DONE**

**Objetivo:** arnés SDD y decisiones MVP antes de código de app.

**Por qué este orden:** evita reescribir arquitectura a mitad de scaffold; fija límites 🚫 y stack.

**Entregables (hechos)**

- `AGENTS.md`, `MEMORY.md`, `docs/constitution.md`
- `docs/anteproyecto-cambios.md`, `docs/plan-fases.md` (este fichero, regenerado)
- Spec ancla `docs/specs/000-overview/spec.md`
- Skills en `.agents/skills/` + `skills-lock.json`
- Logo en `assets/branding/melodix-logo.png`

**Skills / docs / MCP**

- Docs anteriores; no requiere skills RN aún.

**Specs**

- `docs/specs/000-overview/` (ancla) — ya existe.

**DoD**

- [x] Docs coherentes entre sí (constitución, plan, AGENTS, MEMORY, overview).
- [x] Decisiones MVP en MEMORY con porqué.
- [x] Límites 🚫 (no scraping / no key en cliente) explícitos.
- [x] Residual: MEMORY refleja “plan regenerado” y próximo paso = F1 (cierre documental de F0).

**Fuera de alcance:** `create-expo-app`, claves, código de app.

**Estimación:** S (cerrada).

---

## Fase 1 — Scaffold + design system · **DONE**

**Objetivo:** app Expo arrancable con tokens dark/rojo, tabs, branding y shell UI (sin backend).

**Por qué este orden (y por qué fusionar scaffold + design system):** configurar NativeWind **con tokens desde el día 1** evita rehacer tema, splash y stubs. Validar navegación + look de marca desbloquea todas las pantallas posteriores sin deuda visual.

**Entregables**

- Expo SDK 58 + TypeScript + Expo Router + NativeWind 4.2.7
- Tokens: fondo dark, acento rojo `#C41E20`, tipografía Outfit / espaciado (`constants/theme.ts` + `tailwind.config.js`)
- Logo Melodix en splash / icon (`assets/branding/melodix-logo.png`)
- Tabs shell: Inicio, Buscar, Biblioteca, Perfil (stubs con empty states)
- Mini-player stub fijo sobre la tab bar (sin audio real)
- `AGENTS.md` con comandos reales; spec `docs/specs/001-scaffold-shell/`

**Skills / docs / MCP**

- `.agents/skills/react-native-best-practices/SKILL.md` (obligatorio antes de código RN)
- `.agents/skills/vercel-react-native-skills/SKILL.md` — categorías `navigation-`, `ui-`, `rendering-`
- Logo: `assets/branding/melodix-logo.png`
- Opcional debug UI: `.agents/skills/radon-mcp/SKILL.md`

**Specs**

- `docs/specs/001-scaffold-shell/spec.md`

**DoD**

- [x] `npx expo start` abre Metro (Android / emulador / Expo Go). Verificar en dispositivo con Expo Go.
- [x] Tabs navegan; stubs no crashean (`tsc --noEmit` OK).
- [x] Tema dark + acento rojo visible y centralizado en tokens (no hardcode suelto en cada pantalla).
- [x] Logo en splash/branding.
- [x] Mini-player stub visible encima de la tab bar (`MelodixTabBar`).
- [x] `AGENTS.md` lista comandos reales de la app.

**Fuera de alcance:** Supabase, Auth, YouTube, anuncios, playlists reales, motion avanzada.

**Estimación:** M (cerrada).

---

## Fase 2 — Auth + schema base + RLS · **DONE**

**Objetivo:** identidad y Postgres con RLS; sesión usable en la app.

**Por qué este orden:** gate, playlists y favoritos dependen de usuario + servidor. Auth temprano evita mockear identidad y reescribir guards después.

**Entregables (hechos)**

- Proyecto Supabase cloud `melodix` (ref `dcbpqkabfkcodwakgykl`, eu-west-1)
- Auth email/password: registro, login, logout, persistencia de sesión (AsyncStorage)
- Esquema `profiles` ligado a `auth.users` (incl. `last_ad_watched_at` nullable)
- RLS: usuario solo lee/actualiza lo suyo; trigger crea perfil en signup
- Cliente Supabase en la app; pantallas auth mínimas (estilo tokens F1)
- `.env.example` sin secretos; `.env` en `.gitignore`

**Skills / docs / MCP**

- Skill Supabase del entorno (plugin Cursor: `supabase` / `supabase-postgres-best-practices`) **antes** de migraciones/RLS
- UI auth: `.agents/skills/vercel-react-native-skills/SKILL.md` (`ui-`, `navigation-`)
- `docs/constitution.md` §2–4; `docs/anteproyecto-cambios.md` § backend

**Specs**

- `docs/specs/002-auth-profiles/` — EARS auth + RLS + perfil

**DoD**

- [x] Registro e login cableados (probar en dispositivo; en Dashboard desactivar Confirm email para MVP).
- [x] Sesión persiste al reiniciar la app (AsyncStorage + `persistSession`).
- [x] RLS verificado (usuario A no lee datos de B; `anon` sin GRANT).
- [x] Sin secretos en el repo (`.env` gitignored; solo `.env.example`).

**Fuera de alcance:** UI completa del gate (solo columna/timestamp si se crea), YouTube, CRUD playlists/likes (tablas se pueden bosquejar; CRUD en F6).

**Estimación:** M (cerrada).

---

## Fase 3 — Gate anuncio 24 h · **DONE**

**Objetivo:** freemium demostrable con vídeo simulado y timestamp en servidor.

**Por qué este orden:** tras Auth, el guard protege player/biblioteca **antes** de invertir en features de contenido. Evita enganchar el gate a medias al final.

**Entregables (hechos)**

- Flujo de anuncio simulado (~20 s, UI fullscreen con progreso; sin saltar hasta terminar)
- Persistencia servidor de `last_ad_watched_at` vía RPC `mark_ad_watched()` (`now()`)
- Guard de acceso: sin ventana 24 h válida → `(ad-gate)`; con acceso → `(tabs)`
- Tras completar anuncio → actualizar timestamp y conceder acceso
- Lógica pura en `lib/ad-gate.ts` (testeable); trigger bloquea forge del timestamp desde el cliente
- Spec `docs/specs/003-ad-gate-24h/`

**Skills / docs / MCP**

- Lógica pura + UI: `react-native-best-practices/SKILL.md`
- Video UI simple: `vercel-react-native-skills` (`ui-`)
- Spec overview requisitos gate; constitución § freemium
- Supabase MCP: migración `ad_gate_rpc` aplicada en `melodix`

**Specs**

- `docs/specs/003-ad-gate-24h/` — EARS ventana 24 h, bloqueo, completado, no confiar solo en cliente

**DoD**

- [x] Sin anuncio reciente → contenido protegido bloqueado.
- [x] Tras ver anuncio → acceso 24 h.
- [x] Expiración (o simulación en test) vuelve a pedir anuncio.
- [x] Timestamp validado/escrito vía servidor (Supabase).

**Fuera de alcance:** AdMob, IAP, skip, analytics de ads.

**Estimación:** M (cerrada).

---

## Fase 4 — Player YouTube IFrame + cola / prefetch · **DONE**

**Objetivo:** reproducción oficial fluida (play/pause/next/prev) con store de cola y mini-player real.

**Por qué este orden (y por qué NO fusionar con búsqueda):** el player es el mayor riesgo técnico (WebView/IFrame, políticas de tamaño, lifecycle). Validarlo con `videoId` fijos aísla bugs de embed frente a cuotas/API. La búsqueda solo encola resultados encima de un player ya estable.

**Entregables (hechos)**

- Integración IFrame oficial (`react-native-youtube-iframe` + `react-native-webview`)
- Store cola (Zustand): `stores/playerStore.ts` — queue, currentIndex, play/pause/next/prev, status
- Prefetch: siguiente `videoId` en store; shell montado en tab bar; sin segundo player oculto
- Mini-player real (`MiniPlayer`) + pantalla modal `/player`
- Demo 5 `videoId` fijos en Inicio (`constants/demo-tracks.ts`)
- Enganche al gate F3 (tabs solo con acceso 24 h)

**Skills / docs / MCP**

- `.agents/skills/react-native-best-practices/SKILL.md`
- `.agents/skills/react-native-best-practices/references/audio/SKILL.md` — patrones de cola/sesión; **adaptar** a IFrame (no usar extractores; no `react-native-audio-api` para streams YT)
- `vercel-react-native-skills` — `react-state-`, `ui-`, `rendering-`
- Opcional gestos en mini-player: `references/gestures/SKILL.md`
- Debug: `radon-mcp/SKILL.md`
- Constitución: player visible, sin scraping

**Specs**

- `docs/specs/004-youtube-player/` — EARS controles, cola, prefetch, tamaño embed, mini-player

**DoD**

- [x] Play/pause y next/prev cambian pista sin desmontar el shell del player.
- [x] Embed con tamaño mínimo visible conforme a políticas.
- [x] Prefetch documentado y aceptable en demo (latencia next).
- [x] Sin scrapers ni streams crudos.
- [x] Mini-player refleja estado real.

**Fuera de alcance:** Data API search, playlists servidor, equalizer, background audio más allá de lo que permita el embed.

**Estimación:** L (cerrada).

---

## Fase 5 — Búsqueda vía Edge Function · **DONE*** (código; secret key pendiente humano)

**Objetivo:** catálogo amplio con YouTube Data API v3; API key solo en servidor.

**Por qué este orden:** requiere Auth/Supabase (F2) y player (F4) para “buscar → reproducir”. Separada del player para no mezclar fallos de cuota/red con fallos de WebView.

**Entregables (hechos en código)**

- Edge Function `youtube-search`: `search.list` (Data API v3); key solo en secret `YOUTUBE_API_KEY`
- JWT obligatorio (`verify_jwt` + `getUser`); rate-limit ~30/min/usuario
- UI Buscar: debounce 450 ms, lista (título, canal, thumbnail, `videoId`), vacío/error/cuota/misconfig
- Tap resultado → `playNow` en player F4
- Mapeo API → `Track` en `lib/youtube-search.ts`

**Skills / docs / MCP**

- Skill Supabase (Edge Functions + secrets)
- Listas: `vercel-react-native-skills` — **`list-performance-*` (CRITICAL)** (FlatList + fila memo + expo-image; sin FlashList extra)
- `react-native-best-practices/SKILL.md`
- `docs/anteproyecto-cambios.md` § búsqueda / seguridad claves

**Specs**

- `docs/specs/005-youtube-search/` — EARS búsqueda, errores, no key en cliente, enlace a cola

**DoD**

- [x] Cableado app → Edge Function **sin** exponer la API key (cliente solo anon + JWT).
- [x] Tap resultado → reproduce en player F4 (`playNow`).
- [x] Errores de red/cuota/misconfig con mensaje usable.
- [x] Debounce activo (450 ms).
- [ ] **Bloqueo externo:** `YOUTUBE_API_KEY` en secretos Supabase + prueba E2E con resultados reales (humano).

**Fuera de alcance:** Deezer, ML/recomendaciones, historial de búsquedas persistente (post-MVP).

**Estimación:** M (cerrada en código; DoD completo al setear secret).  
**Pre-req externo:** API key YouTube Data API v3 → `supabase secrets set YOUTUBE_API_KEY=...`.

---

## Fase 6 — Playlists + favoritos · **DONE**

**Objetivo:** biblioteca personal sincronizada en Supabase.

**Por qué este orden:** necesita `videoId` reales (F5) y Auth/RLS (F2). Reproducir playlist reutiliza la cola F4 sin reinventar el player.

**Entregables (hechos)**

- Tablas + RLS: `favorites`, `playlists`, `playlist_tracks` (metadatos denormalizados; favoritos ≠ playlist especial)
- CRUD UI: crear/renombrar/borrar playlist; add/remove pista; reordenar ↑↓; like/unlike
- Reproducir / aleatorio → `setQueue` del player F4
- Biblioteca tab real + like/add desde Buscar, mini-player y `/player`
- Spec `docs/specs/006-playlists-favorites/`

**Skills / docs / MCP**

- Supabase + postgres best practices (schema, RLS, índices)
- Listas: `vercel-react-native-skills` (`list-performance-`, `ui-`)
- `react-native-best-practices/SKILL.md`

**Specs**

- `docs/specs/006-playlists-favorites/` — EARS CRUD, sync, play-from-playlist, RLS

**DoD**

- [x] CRUD playlists E2E con usuario autenticado (código + migración cloud).
- [x] Favoritos sincronizan entre sesiones (tabla `favorites` + store).
- [x] Reproducir desde biblioteca usa el player existente.
- [x] RLS: solo dueño; `anon` sin GRANT; policies con `(select auth.uid())`.

**Fuera de alcance:** playlists colaborativas, sharing público, import Spotify.

**Estimación:** M (cerrada).

---

## Fase 7 — Home / perfil / pulido + motion ligera · **DONE**

**Objetivo:** recorrido demo coherente (dark+rojo), estados vacíos y motion sutil.

**Por qué este orden:** pulir cuando las features existen evita rediseñar pantallas vacías dos veces. Motion al final no bloquea lógica.

**Entregables (hechos)**

- Home: saludo por hora, Me gusta / playlists recientes, cola actual o demos, empty útil
- Perfil: avatar/iniciales, email, estado gate 24 h, logout
- Empty / loading / error amigables en Home, Buscar, Biblioteca
- Motion ligera: fade/slide secciones, press en filas, aparición mini-player
- Spec `docs/specs/007-home-polish/`

**Skills / docs / MCP**

- `.agents/skills/react-native-best-practices/references/animations/SKILL.md`
- `vercel-react-native-skills` — `animation-`, `ui-`, `navigation-`
- Opcional: `references/gestures/SKILL.md`
- Debug visual: `radon-mcp/SKILL.md`

**Specs**

- `docs/specs/007-home-polish/` — EARS home, perfil, motion, marca

**DoD**

- [x] Demo sin pantallas “TODO” rotas: login → gate → buscar → play → next → like → playlist.
- [x] UI coherente dark + rojo + logo.
- [x] Gate, búsqueda, player y biblioteca enlazados en un flujo.
- [x] Al menos 2–3 motions intencionales, no decorativas excesivas.

**Fuera de alcance:** tema claro, i18n multi-idioma, onboarding largo, animaciones pesadas/Skia salvo necesidad clara.

**Estimación:** M (cerrada).

---

## Fase 8 — QA, EAS, README y defensa · **DONE**

**Objetivo:** prototipo defendible, reproducible y alineado al anteproyecto.

**Por qué este orden:** tests y build sobre el MVP integrado; README y checklist de defensa cierran el ciclo académico.

**Entregables (hechos)**

- Tests Jest: `lib/ad-gate.test.ts`, `lib/player-queue.test.ts` (`npm test`); smoke E2E = `docs/qa-checklist.md`
- EAS: `eas.json` (preview APK) + `android.package` / `ios.bundleIdentifier` en `app.json`; comandos en README (build cloud tras `eas login` humano)
- `README.md`: setup, env, secret YouTube, scripts, fases, límites IFrame
- Checklist defensa/QA: `docs/qa-checklist.md` (alineada a anteproyecto §6)
- Sync: MEMORY = MVP listo para defensa; AGENTS con test/EAS; spec `docs/specs/008-hardening/`

**Skills / docs / MCP**

- Skills RN solo si hay bugs de UI en QA (`radon-mcp`, best-practices)
- `docs/anteproyecto-cambios.md` §6 checklist
- Constitución § verificación

**Specs**

- `docs/specs/008-hardening/` — cierre docs/QA/EAS (sin feature de producto nueva)

**DoD**

- [x] Config EAS + comandos documentados (APK cloud opcional tras login Expo del usuario).
- [x] README permite a un tercero entender setup (sin secretos).
- [x] Checklist de defensa/QA creada.
- [x] MEMORY refleja cierre MVP.
- [x] Nada 🚫 en el árbol; sin secretos en git; `.gitignore` reforzado.
- [x] `tsc --noEmit` + `npm test` OK.

**Fuera de alcance:** Play Store pública, CI complejo, iOS salvo petición explícita.

**Estimación:** M (cerrada).  
**Pendientes humanos:** `YOUTUBE_API_KEY` (F5 E2E); `eas login` + build preview si se quiere APK.

---

## Decisiones de eficiencia (respecto al plan 0–8 antiguo)

| Decisión | Motivo |
|----------|--------|
| **Fusionar scaffold + design system (nueva F1)** | NativeWind sin tokens obliga a retocar todas las pantallas; branding y tabs se validan juntos. |
| **No fusionar player + búsqueda** | Riesgos ortogonales (WebView/embed vs cuota/Edge/key). Player con `videoId` fijos desbloquea demo parcial antes de la key. |
| **Gate (F3) antes que player (F4)** | El guard se diseña una vez; el player se engancha a rutas ya protegidas. F4 puede empezar en paralelo mental con videoIds si F2 está lista, pero el DoD de gate no espera al player. |
| **Biblioteca (F6) después de búsqueda** | Los ítems necesitan `videoId` + metadatos reales; evita schemas “pista inventada”. |
| **Pulido/motion (F7) casi al final** | Evita animar stubs y rehacer Home dos veces. |
| **Hardening = F8 (no F9 extra)** | Mismos entregables que la “F9” del brief; una fase menos de ceremonia. |

**Paralelización permitida (solo sin dependencia dura):**

- Tras F2: preparar proyecto Google Cloud / API key YouTube (humano) mientras se hace F3.
- Tras F1: borrador de schema SQL en docs mientras se cierra design tokens (sin migrar a producción hasta F2).
- No abrir dos fases de implementación de app a la vez.

---

## Cómo trabajar en modo plan

1. Abrir **solo** la fase activa.
2. **Antes de UI/RN/audio:** leer skills en `.agents/skills/` (ver `AGENTS.md`).
3. Feature grande → crear `docs/specs/NNN-…/{spec,plan,tasks}.md` (EARS).
4. Implementar → DoD → MEMORY → siguiente fase.
5. Scope creep: si no está en Entregables ni en la spec de la fase, **no entra**.
6. Cambio de arquitectura → fila en `docs/anteproyecto-cambios.md` + MEMORY.

---

## Trazabilidad requisitos → fases

| Requisito (overview) | Fase |
|----------------------|------|
| Auth / perfiles / RLS | 2 |
| Gate anuncio 24 h | 3 |
| Player + cola + prefetch | 4 |
| Búsqueda Data API | 5 |
| Playlists + favoritos | 6 |
| Home / perfil / pulido | 7 |
| Tests + EAS + README defensa | 8 |
