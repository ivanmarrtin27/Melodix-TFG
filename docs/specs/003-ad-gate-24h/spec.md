# Spec 003 — Gate anuncio 24 h

**Estado:** implementada (Fase 3)  
**Fase relacionada:** 3  
**Idioma:** español (EARS)

---

## Objetivo

Freemium demostrable: vídeo/anuncio simulado (~20 s), timestamp `last_ad_watched_at` en servidor, y guard de navegación que bloquea tabs de contenido si la ventana de 24 h no es válida. Sin AdMob, sin YouTube, sin playlists.

---

## Alcance

| Incluye | Excluye |
|---------|---------|
| Pantalla fullscreen de anuncio simulado (~20 s) | AdMob / IAP / skip de pago |
| Progreso visible; saltar bloqueado hasta terminar | Player YouTube / búsqueda (F4–F5) |
| RPC `mark_ad_watched()` → `now()` en servidor | CRUD playlists / likes (F6) |
| Helper puro `hasValidAccess` + fetch de perfil | Confiar solo en AsyncStorage local |
| Guard: sin acceso → `(ad-gate)`; con acceso → `(tabs)` | Analytics de anuncios |

---

## Modelo / servidor

- Columna existente: `profiles.last_ad_watched_at` (nullable).
- RPC `mark_ad_watched()`: escribe `now()`; única vía permitida para cambiar la columna (trigger de protección).
- RPC `has_valid_ad_access()`: `true` si el perfil del caller tiene timestamp en las últimas 24 h (reloj servidor).
- Migración: `supabase/migrations/20261127120000_ad_gate_rpc.sql`

---

## Lógica pura (cliente)

- `lib/ad-gate.ts`: `hasValidAccess`, `msUntilAccessExpires`, `formatAccessRemaining`, constantes `AD_ACCESS_WINDOW_MS` / `AD_DURATION_MS`.
- El cliente **no** inventa el timestamp: lo recibe del servidor tras el RPC o al leer el perfil.

---

## Requisitos EARS

### Acceso

- **IF** el usuario autenticado no tiene `last_ad_watched_at` válido en las últimas 24 h, **THEN THE SYSTEM SHALL** mostrar el flujo de anuncio y **SHALL NOT** permitir las tabs de contenido.
- **IF** el usuario tiene `last_ad_watched_at` dentro de las últimas 24 h (según datos del servidor), **THEN THE SYSTEM SHALL** permitir el acceso a las tabs.
- **WHEN** expira la ventana de 24 h, **THE SYSTEM SHALL** volver a exigir el anuncio antes del contenido.

### Anuncio

- **WHILE** el anuncio simulado no ha terminado, **THE SYSTEM SHALL** bloquear el salto / continuar.
- **WHEN** el anuncio simulado completa su duración (~20 s), **THE SYSTEM SHALL** invocar `mark_ad_watched()` en el servidor y, si tiene éxito, conceder acceso.

### Seguridad

- **THE SYSTEM SHALL** persistir `last_ad_watched_at` en Supabase (no solo en almacenamiento local).
- **THE SYSTEM SHALL** fijar el timestamp con el reloj del servidor (`now()` vía RPC).
- **THE SYSTEM SHALL NOT** permitir que un cliente autentique escriba un `last_ad_watched_at` arbitrario (protección por trigger + RPC).
- **THE SYSTEM SHALL NOT** usar `service_role` en el cliente Expo.

### UI

- **THE SYSTEM SHALL** presentar el gate en español, fullscreen, con progreso claro y tokens Melodix (dark + rojo).
- **WHEN** falle el registro del anuncio, **THE SYSTEM SHALL** mostrar error y permitir reintentar el RPC sin exigir re-ver el anuncio completo.

---

## Cómo probar expiración (manual)

En SQL Editor (mismo transaction), para un usuario de prueba:

```sql
select set_config('melodix.allow_ad_mark', 'on', true);
update public.profiles
set last_ad_watched_at = now() - interval '25 hours'
where id = '<user-uuid>';
```

Reiniciar/refrescar la app → debe volver a `(ad-gate)`.  
Lógica pura: `hasValidAccess(ts, new Date('…'))` en `lib/ad-gate.ts` (tests formales en F8).

---

## DoD (trazabilidad Fase 3)

Ver checklist en `docs/plan-fases.md` § Fase 3.
