# MEMORY.md — Melodix

Estado vivo del proyecto. Actualizar al **cerrar cada fase** o al tomar una decisión.

## Estado actual

- **Modo activo: UI-2 Home DONE** — Inicio funcional estilo Melodix-Web; urbano como default; mini-player; shell negro/rojo `#e11d2e`. Plan: `docs/ui-reset.md`. Análisis web: `docs/melodix-web-analisis.md`.
- **Capa UI:** Home **DONE**. Siguiente: **Search** cuando lo diga el usuario.
- **Fase plan MVP:** **F0–F8 DONE** (infra). Audio = YouTube IFrame. Sin yt-dlp.
- **Infra conservada:** Supabase Auth/guest, ad-gate RPC, EF `youtube-search`, player store + `YoutubePlayerHost`/`YoutubeEmbed`, library libs/schema, env/migrations, `AuthContext`.
- **Home:** orden = saludo/accesos/hero → Novedades urbanas → Lo último escuchado → Top urbano → Artistas del momento → Top 50 trap/reggaeton (searches Deezer + seeds, no chart pop); play = resolve título+artista.
- **Plataforma:** Expo Go Android preferido; un solo Metro.
- **Verificación (2026-11-27 Home seeds):** `tsc --noEmit` OK; catálogo seed ES/LATAM.
- **Supabase:** `melodix` (`dcbpqkabfkcodwakgykl`); EF + secret YouTube en servidor.
- **EAS / smoke QA:** pendientes humanos (tras capas UI útiles).

## Decisiones (con porqué)

| Decisión | Porqué |
|----------|--------|
| **Home seeds urbano ES/LATAM (2026-11-27)** | Usuario rechazó catálogo genérico; Inicio anclado a Quevedo/Bad Bunny/Eladio/… + `urbano español`/`trap español` |
| **UI-2 Home + urbano default (2026-11-27)** | Usuario pidió Home sencillo/funcional + predeterminado “lo nuevo urbano” (Deezer urban/reggaeton/latin) |
| **Resolve estricto título+artista** | Prohibido fallback a demos ajenas; si EF no encuentra → alert |
| **UI-1 shell icons (2026-11-27)** | Usuario confirmó plan; port visual mínimo desde Melodix-Web (tabs+iconos+negro/rojo) sin features |
| **UI wipe EMPTY (2026-11-27)** | Usuario furioso con UI; orden explícita: borrar toda interfaz, stubs negros, reconstruir desde 0. Infra intacta. Doc: `docs/ui-reset.md` |
| **UI reset por capas (UI-1…5)** | Shell primero; luego Home → Search → Library → Profile → Player |
| **Sin fallbacks cruzados en Home** | Taps de álbum/artista no deben caer a demos ajenas; play solo demos explícitas o resolve con query correcto |
| **Rebuild UI previo (R0–R6)** | Histórico: port parcial Melodix-Web; supersedido |
| **Conservar toggle cover\|video + IFrame ≥200×200** | UX música-first acordada + ToS YouTube; reimplementar en UI futura |
| **No portar yt-dlp / streamFallback del web** | Viola ToS; no defendible en memoria académica |
| **Supabase** (no Firebase) | Auth + SQL + RLS + Edge Functions encajan con playlists/favoritos/timestamps |
| **Anuncio simulado 24 h** (no AdMob en MVP) | Demuestra freemium; en shell = auto-OK stub |
| **YouTube Data API + IFrame oficial** | Catálogo amplio defendible académicamente |
| **No scraping / innertube / yt-dlp** | Viola ToS |
| **Favoritos en v1** | Biblioteca útil desde el MVP |
| **Key YouTube en Edge Function** | Evita filtrar cuota/credenciales en el cliente |
| **Deezer solo covers/metadata (no audio full)** | Portadas; preview 30s opcional |
| **UX música-first + IFrame visible ≥200×200** | YT no ofrece audio-only oficial |
| **Un solo `YoutubePlayerHost`** | Mini = chrome; IFrame legal en host root |
| **Expo SDK 58** | Plantilla estable actual |
| **NativeWind 4.2.7 + Tailwind 3.4** | Estable en producción |
| **Tipografía Outfit** | Compatible Expo Go vía `useFonts` |
| **Acento `#e11d2e`** | Unificado con Melodix-Web (tokens conservados) |
| **Proyecto Supabase dedicado `melodix`** | No reutilizar proyecto de finanzas |
| **Sesión en AsyncStorage** | Patrón oficial Expo + Supabase |
| **Modo invitado** | Demo rápida; gate 24 h local para guest |
| **RLS estricto en `profiles`** | Solo propios; insert vía trigger |
| **RPC `mark_ad_watched()`** | Timestamp solo con `now()` servidor |
| **Zustand para cola** | Ligero; lógica pura en `lib/player-queue.ts` |
| **Búsqueda solo vía EF** | Key nunca en cliente |
| **F8 = Jest lógica pura + smoke manual** | Bajo coste |

## Errores a evitar

- No citar Meulify en docs de anteproyecto
- Wrappers no oficiales / scraping
- API key en el bundle de Expo
- Gate 24 h solo AsyncStorage para cuentas reales
- Abrir varias fases a la vez o meter AdMob “de paso”
- Reescribir PDF/PPTX sin `docs/anteproyecto-cambios.md`
- Codificar UI/RN/audio sin leer skills en `.agents/skills/`
- Confirm email ON sin deep links en dev
- UPDATE directo de `last_ad_watched_at` (usar RPC)
- Segundo YouTube WebView oculto “para prefetch”
- Ocultar IFrame con opacity/1px/off-screen
- Descargar audio full de Deezer
- Commitear secretos / `service_role` en cliente
- Fallbacks de demo cruzados
- `transform: undefined` en estilos Fabric
- Portar yt-dlp / streamFallback del web
- Meter Search/Library ricos sin que el usuario lo pida

## Próximos pasos

1. **Search** cuando diga el usuario (UI-3).
2. Luego Library → Profile → Player rico.
3. Smoke humano cuando haya UI útil. Humanos: Confirm email / EAS opcionales.

## Historial breve

- **2026-11-27:** Top 50 Home → trap/reggaeton/urbano + seeds (ya no chart pop Deezer); título «Top 50 trap y reggaeton»; `tsc` OK.
- **2026-11-27:** Home catálogo → seeds urbano ES/LATAM (Quevedo/Bad Bunny/Eladio…); sin chart genérico; `tsc` OK.
- **2026-11-27:** **UI-2 Home DONE** — saludo, hero urbano, acceso rápido, novedades urbanas, top, artistas; resolve YT estricto; mini-player; player toggle portada/vídeo; `tsc` OK; clone web borrado.
- **2026-11-27:** **UI-1 shell DONE** — análisis Melodix-Web; tabs pill + iconos; stubs; auth logo/rojo.
- **2026-11-27:** **UI WIPED EMPTY** — orden usuario: borrar toda interfaz. Infra intacta bajo EMPTY.
- **2026-11-27:** **UI-0 DONE** (histórico) — shell tabs+mini; supersedido por wipe EMPTY.
- **2026-11-27:** Web darkMode / web OK / Rebuild R0–R6 / F0–F8 — ver commits/docs históricos; infra intacta.
