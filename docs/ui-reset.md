# Reset UI Melodix — shell icons

**Fecha:** 2026-11-27  
**Estado:** **UI-1 shell DONE** — fondo negro + acento rojo + tabs con iconos + stubs de apartado.  
**Decisión:** tirar **toda la interfaz RN** y reconstruir desde 0 con el usuario.  
**Audio:** solo YouTube IFrame oficial (`react-native-youtube-iframe`). **Prohibido** yt-dlp / streams / audio-only oculto.  
**Plan MVP histórico:** `docs/plan-fases.md` (F0–F8). Rebuilds previos supersedidos.  
**Análisis web:** `docs/melodix-web-analisis.md`

---

## Conservar (no borrar)

| Área | Rutas |
|------|--------|
| Expo + TS + NativeWind + Outfit | `package.json`, babel/metro, `global.css`, fonts |
| Tokens (referencia futura) | `constants/theme.ts`, `constants/layout.ts`, `tailwind.config.js` |
| Supabase + Auth + guest | `lib/supabase.ts`, `contexts/AuthContext.tsx`, `lib/guest-storage.ts` |
| Ad-gate 24 h + RPC | `lib/ad-gate.ts`, migraciones; pantalla = auto-OK stub |
| Edge Function búsqueda | `supabase/functions/youtube-search/`, `lib/youtube-search.ts` |
| Player store + cola + host IFrame | `stores/playerStore.ts`, `lib/player-queue.ts`, `YoutubePlayerHost`, `YoutubeEmbed` |
| Library schema + libs + store | migraciones, `lib/library.ts`, `stores/libraryStore.ts` |
| Env / docs producto | `.env.example`, constitution, anteproyecto, QA, specs |

---

## Estado UI-1 shell (este turno)

| Pieza | Qué hay |
|-------|---------|
| `components/navigation/` | `MelodixTabBar` (pill flotante + iconos `expo-symbols`) + `TabStubScreen` |
| `app/(tabs)/*` | Stubs negros con título (Inicio / Buscar / Biblioteca / Perfil) |
| `app/(tabs)/_layout.tsx` | Custom `MelodixTabBar`; sin mini-player |
| `app/player.tsx` | Stub `Player` |
| `app/(auth)/*` | Logo + fondo negro + botón rojo **Continuar** (guest) |
| `app/(ad-gate)/*` | Auto `markAdWatched` + botón rojo `OK` |
| Auth wiring | `AuthProvider` + redirects en root intactos |

---

## Capas (reinicio)

| Capa | Entrega | Estado |
|------|---------|--------|
| **EMPTY** | Wipe total UI; app negra usable (guest → tabs). | **DONE** |
| **UI-1 shell** | Tabs + iconos + fondo negro/rojo; stubs de apartado; auth coherente. | **DONE** |
| **UI-2…5** | Home → Search → Library → Profile → Player. | Pendiente (siguiente = Home cuando diga el usuario) |

---

## Cómo abrir el shell

1. `npx expo start` → Expo Go / emulador / web.  
2. Auth negra → logo Melodix → **Continuar** (guest).  
3. Ad-gate auto-concede o tocar **OK**.  
4. Tabs pill: Inicio / Buscar / Biblioteca / Perfil (icono rojo al activo).  
5. Sin mini-player, sin Home rico. Infra (Supabase, store, IFrame host) sigue viva debajo.

## Siguiente

**Home** cuando el usuario lo diga (UI-2). Sin features en otras tabs hasta entonces.
