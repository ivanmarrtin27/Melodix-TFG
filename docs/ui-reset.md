# Reset UI Melodix — shell + Home

**Fecha:** 2026-11-27  
**Estado:** **UI-2 Home DONE** — Inicio funcional estilo Melodix-Web; urbano default; mini-player; shell tabs negro/rojo `#e11d2e`.  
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

## Estado UI-2 Home (este turno)

| Pieza | Qué hay |
|-------|---------|
| `app/(tabs)/index.tsx` | Home: saludo, hero urbano, acceso rápido, recientes (cola), novedades urbanas, lo nuevo urbano, top, artistas |
| `lib/home-catalog.ts` | Catálogo Deezer anclado a seeds urbano ES/LATAM (Quevedo, Bad Bunny, Eladio…) + `urbano español`/`trap español` |
| `lib/resolve-playback.ts` + `lib/play-catalog.ts` | Resolve título+artista vía EF; sin demos cruzadas; error/toast si falla |
| `components/home/*` | Header, hero, shortcuts, filas álbum/pista/artista |
| `components/player/MiniPlayer.tsx` | Chrome mini negro/rojo encima del tab pill |
| `app/player.tsx` | Player simple + toggle Portada / Vídeo |
| `app/(tabs)/*` resto | Stubs Buscar / Biblioteca / Perfil |
| Auth / ad-gate | Logo + Continuar (guest); ad-gate auto-OK |

---

## Capas (reinicio)

| Capa | Entrega | Estado |
|------|---------|--------|
| **EMPTY** | Wipe total UI; app negra usable (guest → tabs). | **DONE** |
| **UI-1 shell** | Tabs + iconos + fondo negro/rojo; stubs de apartado; auth coherente. | **DONE** |
| **UI-2 Home** | Inicio funcional + urbano default + mini + player ligero. | **DONE** |
| **UI-3…5** | Search → Library → Profile → Player rico. | Pendiente |

---

## Cómo probar Home

1. `npx expo start` → Expo Go / emulador.  
2. Auth → **Continuar** (guest) → ad-gate **OK**.  
3. Inicio: hero **Novedades urbanas** + lista urbano + top.  
4. Tap álbum/canción → resolve YouTube (título+artista); si falla, alert (no otra pista).  
5. Mini-player aparece sobre tabs; tap abre `/player` (toggle portada/vídeo).  
6. **Me gusta** en guest → CTA login. Guest sí puede reproducir.

## Siguiente

**Search** cuando el usuario lo diga (UI-3).
