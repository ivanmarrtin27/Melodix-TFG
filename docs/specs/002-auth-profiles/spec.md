# Spec 002 — Auth + profiles + RLS

**Estado:** implementada (Fase 2)  
**Fase relacionada:** 2  
**Idioma:** español (EARS)

---

## Objetivo

Identidad email/password con Supabase Auth, tabla `profiles` ligada a `auth.users`, RLS estricto y sesión persistente en la app Expo. Sin gate 24 h (solo columna preparada), sin YouTube ni playlists.

---

## Alcance

| Incluye | Excluye |
|---------|---------|
| Registro / login / logout | Gate anuncio UI (F3) |
| Persistencia de sesión (AsyncStorage) | YouTube / Edge Functions |
| `profiles` + trigger on signup | CRUD playlists / likes (F6) |
| RLS: usuario solo ve/edita lo suyo | Service role en cliente |
| Guards: invitado → auth; autenticado → tabs | Confirmación email obligatoria en prod (dev: desactivar en Dashboard) |

---

## Modelo de datos

`public.profiles`

| Columna | Tipo | Notas |
|---------|------|--------|
| `id` | uuid PK → `auth.users` | cascade delete |
| `email` | text nullable | copiado en signup |
| `display_name` | text nullable | meta o parte local del email |
| `avatar_url` | text nullable | preparado |
| `last_ad_watched_at` | timestamptz nullable | preparado F3; sin lógica de gate |
| `created_at` / `updated_at` | timestamptz | `updated_at` vía trigger |

Migración: `supabase/migrations/20261127110806_create_profiles.sql`

---

## Requisitos EARS

### Auth

- **WHEN** el usuario introduce email y contraseña válidos en registro, **THE SYSTEM SHALL** crear cuenta en Supabase Auth y un perfil asociado vía trigger.
- **WHEN** el usuario inicia sesión con credenciales correctas, **THE SYSTEM SHALL** restaurar sesión y permitir acceso a tabs autenticadas.
- **WHEN** el usuario cierra sesión, **THE SYSTEM SHALL** invalidar la sesión local y redirigir a login.
- **WHILE** exista una sesión persistida, **THE SYSTEM SHALL** restaurarla al reiniciar la app (AsyncStorage).

### Navegación

- **IF** no hay sesión, **THEN THE SYSTEM SHALL** mostrar pantallas de auth y no tabs protegidas.
- **IF** hay sesión, **THEN THE SYSTEM SHALL** permitir el flujo autenticado (F2: hacia tabs; desde F3 el gate 24 h puede interponerse — ver spec 003).

### RLS / seguridad

- **THE SYSTEM SHALL** aplicar RLS para que un usuario autenticado solo lea y actualice su propia fila en `profiles`.
- **THE SYSTEM SHALL NOT** exponer la `service_role` key en el cliente Expo.
- **THE SYSTEM SHALL** usar solo `EXPO_PUBLIC_SUPABASE_URL` y `EXPO_PUBLIC_SUPABASE_ANON_KEY` (o publishable) en el cliente.

### UI

- **THE SYSTEM SHALL** presentar login y registro en español, con tokens dark + rojo Melodix de F1.
- **WHEN** Auth falle, **THE SYSTEM SHALL** mostrar un mensaje de error comprensible sin crashear.

---

## DoD (trazabilidad Fase 2)

Ver checklist en `docs/plan-fases.md` § Fase 2.
