# MIGRATION_PLAN — Melodix reingeniería (Meulify-inspired, legal)

**Branch:** `feat/meulify-inspired-rearch`  
**Principio:** incremental, una slice por sesión; no romper Auth + Home.

---

## Principios

1. **No wipe** del Flutter actual. Adaptar hacia feature-first + providers.
2. **Constitución > inspiración Meulify.** IFrame YouTube; no scraping.
3. Ad-gate 24 h: **documentar y diferir a F8 (final)**.
4. `just_audio` = path B (local/autorizado), nunca rip YouTube.
5. Commits/docs limpios; sin secretos.

---

## Fases de migración (mapa)

| Fase migración | Corresponde | Objetivo | Estado tras este turno |
|----------------|-------------|----------|------------------------|
| **M0** Audit + docs | FASE 0 | AUDIT, ARCHITECTURE, PARITY, REFERENCES, STATUS | **DONE** |
| **M1** Core + theme + media interfaces | FASE 1 | `lib/core/`, tokens, `MediaProvider`s, stubs | **DONE (slice)** |
| **M2** Playback foundation | FASE 2 inicio | `PlaybackController` + deps audio locales | **STARTED** |
| **M3** Player IFrame | plan F5 | Embed oficial + cola/prefetch | Pendiente |
| **M4** Search UX | plan F6 | UI Buscar + EF | Pendiente |
| **M5** Library | plan F7 | Favoritos/playlists Supabase | Pendiente |
| **M6** Ad-gate UI | plan F8 | Anuncio simulado + RPC | **Diferido al final** |
| **M7** Local library polish | post-MVP opcional | Escáner archivos, `audio_service` notif | Stub ahora |
| **M8** QA / APK | plan F9 | Defensa TFG | Pendiente |

---

## Clasificación de componentes (acción)

### KEEP (sin reescritura)

- Auth Google / guest / Apple iOS
- Supabase project, migraciones, EF `youtube-search`
- Home F4 UI + `homeCatalogProvider`
- Deezer client, resolve match, youtube search service
- go_router shell 4 tabs
- Branding logo + dark `#0A0A0A` / accent `#E11D2E`

### REFACTOR (este / próximos turnos)

- `nowPlayingStub` → alimentado por `PlaybackController` (compat bridge)
- `PlayerStatus` en `track.dart` → alinear con state machine unificada
- Theme: API light/AMOLED stubbed
- Music services → adapters que implementan interfaces de dominio

### MIGRATE (construir sobre lo existente)

- Mini-player stub → chrome real (F5)
- Search stub → pantalla búsqueda
- Library stub → favoritos/playlists
- Path local files (just_audio)

### REPLACE (solo si justificado)

- Ningún backend “nuevo” (Firebase, etc.) — **no**
- Ningún player YouTube no oficial — **no**
- `material_ui` → evaluar más adelante; no reemplazar ahora

### DELETE-justified

- Todo Expo/RN (ya eliminado del producto)
- Skills RN / radon-mcp residuales
- Docs port/rebuild RN obsoletos (parcialmente ya limpios)

---

## Decisión de navegación

| Opción | Pros | Contras |
|--------|------|---------|
| A. Inicio / Explorar / Biblioteca / Perfil | Paridad marketing Meulify | Pierde foco “Buscar”; Explorar solapa Home |
| B. Inicio / **Buscar** / Biblioteca / Perfil | Ya implementado; F6 natural | Menos “descubrir” explícito |
| **Elegida: B** | Estabilidad; charts en Home | Explorar = evolutivo dentro de Buscar o Home |

Renombrar a Explorar queda **aplazado** hasta F6 si el producto lo pide.

---

## Orden de implementación (sesiones)

### Sesión actual (M0 + M1 + M2 start)

1. Docs FASE 0 ✅
2. Ampliar `lib/core/` (errors, audio placeholder, re-exports theme)
3. Interfaces `MediaProvider` / Search / Playback / Artwork + adapters Deezer/YT
4. Stub `LocalFileMediaProvider`
5. `PlaybackController` state machine (Idle…Error) + bridge al mini-player
6. Añadir deps `just_audio`, `audio_session` (y `audio_service` si no rompe analyze)
7. Tests + analyze

### Siguiente sesión (M3 / F5)

1. Widget IFrame YouTube oficial (WebView / paquete aprobado)
2. Resolver Deezer → videoId → cargar IFrame
3. Cola + prefetch
4. Mini-player play/pause real (sesión IFrame)
5. Toggle cover | video ≥ 200×200

### Después

- F6 Search → F7 Library → F8 Ad-gate → F9 QA

---

## Dual-path playback (contrato migración)

```
UI (Home / Search / Library / Mini / Full)
        │
        ▼
 PlaybackController  (estado unificado)
        │
   ┌────┴────┐
   ▼         ▼
IFrameSession   LocalAudioSession (just_audio)
(YouTube)       (files / authorized URLs)
```

Un solo `NowPlaying` / media item en UI; el backend de audio cambia según `PlaybackBackend`.

---

## Criterios de no-regresión

- [ ] Login Google / guest siguen funcionando
- [ ] Home carga rails Deezer
- [ ] Tap actualiza mini-player
- [ ] `flutter analyze` limpio
- [ ] `flutter test` verde
- [ ] Sin key YouTube en cliente
- [ ] Sin código de scraping

---

## Rollback

Branch `feat/meulify-inspired-rearch`. Si una slice rompe: revertir commit de esa slice; Auth/Home en commits previos de la branch.
