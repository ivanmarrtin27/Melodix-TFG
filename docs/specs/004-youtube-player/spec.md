# Spec 004 — Player YouTube IFrame + cola

**Estado:** implementada (Fase 4)  
**Fase relacionada:** 4  
**Idioma:** español (EARS)

---

## Objetivo

Reproducción legal con YouTube IFrame Player oficial, cola local (Zustand), controles play/pause/next/prev, prefetch del siguiente `videoId` en memoria, mini-player real y pantalla full. Smoke test con `videoId` fijos (sin Data API).

---

## Alcance

| Incluye | Excluye |
|---------|---------|
| `react-native-youtube-iframe` + `react-native-webview` | YouTube Data API / Edge Function (F5) |
| Store Zustand: queue, index, play/pause/next/prev, status | Playlists / favoritos Supabase (F6) |
| Prefetch = siguiente `videoId` listo en store; shell del player montado en tabs | Segundo player oculto / streams crudos |
| Mini-player real (≥200×200 visible) + pantalla `/player` | Background audio más allá del embed |
| Demo 5 tracks hardcodeados en Inicio | Scraping / innertube / yt-dlp |

---

## Modelo cliente

- `types/track.ts` — `Track`, `PlayerStatus`, `PlayerUiMode`
- `lib/player-queue.ts` — helpers puros (índices, prefetch id, thumbnails, tamaños embed)
- `stores/playerStore.ts` — estado + acciones
- `constants/demo-tracks.ts` — videoIds oficiales de prueba

---

## Prefetch (documentado)

1. El siguiente `videoId` se resuelve en Zustand (`getPrefetchVideoId` / `selectPrefetchVideoId`) mientras suena la pista actual.
2. El shell del IFrame permanece montado en el mini-player (tab bar) al cambiar de tab; next/prev solo cambian `videoId` / `loadToken`.
3. **No** se monta un segundo WebView oculto (política de player visible).
4. Al abrir `/player` (modal), el mini oculta su embed para evitar dos IFrames; al cerrar vuelve el embed del mini.

---

## Requisitos EARS

### Controles

- **WHEN** el usuario pulsa play/pause, **THE SYSTEM SHALL** actualizar `isPlaying` y reflejarlo en el IFrame y en el mini-player.
- **WHEN** el usuario pulsa next y hay pista siguiente, **THE SYSTEM SHALL** avanzar `currentIndex` y cargar ese `videoId` sin desmontar el shell del tab bar.
- **WHEN** el usuario pulsa prev y hay pista anterior, **THE SYSTEM SHALL** retroceder `currentIndex` y cargar ese `videoId`.
- **WHEN** el IFrame emite `ended`, **THE SYSTEM SHALL** avanzar automáticamente a la siguiente pista si existe.

### Cola

- **WHEN** el usuario elige una pista de la demo, **THE SYSTEM SHALL** establecer la cola (`DEMO_TRACKS`) y empezar en el índice elegido.
- **THE SYSTEM SHALL** exponer el `videoId` de prefetch del siguiente ítem mientras hay cola activa.

### Visibilidad / políticas

- **THE SYSTEM SHALL** mostrar el embed con viewport mínimo de 200×200 px (mini y full).
- **THE SYSTEM SHALL NOT** reproducir vía scraping, extracción de streams ni players ocultos.
- **THE SYSTEM SHALL NOT** incluir la API key de YouTube en el cliente.

### UI

- **THE SYSTEM SHALL** sustituir el stub del mini-player por controles y metadatos reales de la pista actual.
- **WHEN** el usuario abre el reproductor full, **THE SYSTEM SHALL** mostrar la pantalla modal `/player` con embed grande y controles.
- **THE SYSTEM SHALL** presentar textos de UI en español y tokens Melodix (dark + rojo).

### Gate

- **THE SYSTEM SHALL** permanecer detrás del guard de anuncio 24 h (F3): sin acceso válido no se alcanzan las tabs ni el player.

---

## DoD (trazabilidad Fase 4)

Ver checklist en `docs/plan-fases.md` § Fase 4.
