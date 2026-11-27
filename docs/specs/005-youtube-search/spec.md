# Spec 005 — Búsqueda YouTube (Edge Function)

**Estado:** implementada (Fase 5) — DoD completo pendiente de `YOUTUBE_API_KEY` en secretos  
**Fase relacionada:** 5  
**Idioma:** español (EARS)

---

## Objetivo

Catálogo amplio vía YouTube Data API v3. La API key vive **solo** en secretos del servidor (Edge Function). La app autenticada busca → recibe metadatos → toca un resultado → encola/reproduce en el player F4.

---

## Alcance

| Incluye | Excluye |
|---------|---------|
| Edge Function `youtube-search` (`search.list`, type=video, part=snippet) | Playlists / favoritos (F6) |
| JWT de usuario requerido (`verify_jwt` + `getUser`) | Historial de búsquedas persistente |
| Rate-limit básico por usuario (~30/min) | Deezer / ML / recomendaciones |
| UI Buscar: debounce, lista, vacío/error/cuota | Key YouTube en cliente o repo |
| Tap → `playNow` en `playerStore` | Scraping / streams / innertube |

---

## Modelo

### Servidor

- Función: `supabase/functions/youtube-search/`
- Secret: `YOUTUBE_API_KEY` (Dashboard o `supabase secrets set`)
- Respuesta OK: `{ results: [{ videoId, title, channelTitle, thumbnailUrl }], query }`
- Errores tipados: `missing_auth`, `rate_limited`, `misconfigured`, `quota_exceeded`, `upstream_error`, …

### Cliente (lógica pura)

- `lib/youtube-search.ts` — `searchYoutube`, `mapSearchResultToTrack`, debounce const, mensajes de error
- `types/youtube-search.ts` — tipos del contrato
- `stores/playerStore.ts` — `playNow` / `enqueue`

### UI

- `app/(tabs)/search.tsx` — input + debounce + estados
- `components/search/SearchResultRow.tsx` — fila memoizada (props primitivas + `expo-image`)

---

## Requisitos EARS

### Seguridad

- **THE SYSTEM SHALL NOT** incluir la API key de YouTube en el bundle Expo, `.env` de la app ni el repositorio.
- **WHEN** un cliente invoca la búsqueda, **THE SYSTEM SHALL** exigir un JWT de usuario Supabase válido.
- **THE SYSTEM SHALL** llamar a YouTube Data API v3 únicamente desde la Edge Function con el secret `YOUTUBE_API_KEY`.

### Búsqueda

- **WHEN** el usuario escribe una consulta no vacía, **THE SYSTEM SHALL** esperar el debounce (~450 ms) antes de invocar la función.
- **WHEN** la función responde con resultados, **THE SYSTEM SHALL** mostrar título, canal, thumbnail y `videoId` por ítem.
- **WHEN** no hay resultados, **THE SYSTEM SHALL** mostrar un estado vacío usable.
- **WHEN** hay error de red, cuota, rate-limit o misconfiguración, **THE SYSTEM SHALL** mostrar un mensaje en español comprensible.

### Reproducción

- **WHEN** el usuario toca un resultado, **THE SYSTEM SHALL** mapearlo a `Track` y reproducirlo vía `playNow` (inserta tras la pista actual si ya hay cola).

### Cuotas / abuso

- **THE SYSTEM SHALL** aplicar un rate-limit básico por usuario en la Edge Function.
- **IF** YouTube responde cuota agotada, **THEN THE SYSTEM SHALL** devolver un error de cuota usable en UI.

---

## Configuración externa (humano)

1. Google Cloud Console → crear/activar **YouTube Data API v3** → crear API key.
2. Restringir la key (API restrictions → solo YouTube Data API v3).
3. En el proyecto Supabase Melodix:
   ```bash
   supabase secrets set YOUTUBE_API_KEY=tu_clave_aqui
   ```
4. Redeploy no obligatorio al cambiar secret (se lee en caliente); sí hace falta deploy de la función al menos una vez.

---

## DoD (trazabilidad Fase 5)

Ver checklist en `docs/plan-fases.md` § Fase 5. Sin secret configurado → DoD **parcial** (código listo; búsqueda real bloqueada con mensaje `misconfigured`).
