# Spec 006 — Playlists + favoritos

**Estado:** implementada (Fase 6)  
**Fase relacionada:** 6  
**Idioma:** español (EARS)

---

## Objetivo

Biblioteca personal del usuario autenticado: favoritos (“Canciones que te gustan”) y playlists CRUD, sincronizados en Supabase con RLS estricto por dueño. Reproducir desde biblioteca reutiliza la cola del player F4 (`setQueue` / `playNow`).

---

## Alcance

| Incluye | Excluye |
|---------|---------|
| Tablas `favorites`, `playlists`, `playlist_tracks` + RLS | Playlists colaborativas / sharing público |
| CRUD playlists (crear, renombrar, borrar) | Import Spotify / YouTube Music |
| Add/remove pistas; reordenar ↑↓ | Catálogo propio Melodix |
| Like / unlike + “añadir a playlist” desde Buscar y player | Dependencia de `YOUTUBE_API_KEY` para F6 |
| Play all / shuffle básico → `playerStore` | Home pulido (F7) |

---

## Modelo de datos

Favoritos son una **tabla propia** (no una playlist especial):

- `favorites` — `(user_id, video_id)` único; metadatos denormalizados (`title`, `channel_title`, `thumbnail_url`)
- `playlists` — `user_id`, `name`, timestamps
- `playlist_tracks` — pertenencia + `position` + mismos metadatos; `user_id` denormalizado para RLS rápido; INSERT exige que la playlist sea del mismo usuario

No hay catálogo de tracks: cada fila guarda lo necesario para pintar lista y encolar en el player.

---

## Cliente

- `lib/library.ts` — API Supabase + helpers puros (`shuffleTracks`, `reorderByIndex`)
- `stores/libraryStore.ts` — cache de `favoriteVideoIds` + lista de playlists
- `types/library.ts` — filas + mapeo ↔ `Track`
- UI: `app/(tabs)/library/*`, `components/library/*`
- Acciones: `LikeButton`, `TrackLibraryActions`, `AddToPlaylistModal`

---

## Requisitos EARS

### Seguridad / RLS

- **THE SYSTEM SHALL** habilitar RLS (force) en `favorites`, `playlists` y `playlist_tracks`.
- **THE SYSTEM SHALL** permitir a `authenticated` solo filas donde `user_id = auth.uid()` (y, en tracks, que la playlist sea propia en INSERT/UPDATE).
- **THE SYSTEM SHALL NOT** conceder acceso a `anon` sobre estas tablas.
- **THE SYSTEM SHALL NOT** usar `service_role` en el cliente Expo.

### Favoritos

- **WHEN** el usuario marca like en una pista conocida, **THE SYSTEM SHALL** insertar/eliminar en `favorites` y reflejar el estado en UI.
- **WHEN** el usuario abre “Canciones que te gustan”, **THE SYSTEM SHALL** listar favoritos ordenados por fecha (más recientes primero).
- **WHEN** el usuario elige Reproducir / Aleatorio, **THE SYSTEM SHALL** llenar la cola del player F4.

### Playlists

- **WHEN** el usuario crea una playlist con nombre no vacío, **THE SYSTEM SHALL** persistirla bajo su `user_id`.
- **WHEN** el usuario renombra o borra una playlist propia, **THE SYSTEM SHALL** actualizar/eliminar solo esa fila.
- **WHEN** el usuario añade una pista a una playlist, **THE SYSTEM SHALL** guardar metadatos y `position` al final.
- **WHEN** el usuario reordena con ↑/↓, **THE SYSTEM SHALL** persistir las nuevas `position`.
- **WHEN** el usuario reproduce una playlist, **THE SYSTEM SHALL** usar `setQueue` en el orden (o shuffle) elegido.

### Sync

- **THE SYSTEM SHALL** cargar favoritos al entrar en tabs autenticados y al enfocar Biblioteca.
- **IF** no hay sesión o Supabase no está configurado, **THEN THE SYSTEM SHALL** mostrar error usable sin crashear.

---

## Verificación

1. Login → gate 24 h → Biblioteca.
2. Desde Inicio/demo o player: like → aparece en favoritos; reiniciar app → persiste.
3. Crear playlist → añadir desde Buscar o player → ver detalle → play / shuffle.
4. Renombrar, reordenar ↑↓, quitar pista, borrar playlist.
5. (Opcional SQL) usuario A no ve filas de B.
