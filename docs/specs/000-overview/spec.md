# Spec 000 — Overview MVP Melodix

**Estado:** ancla (visión + requisitos de alto nivel)  
**Fase relacionada:** 0 (gobierna el resto)  
**Idioma:** español (EARS)

---

## Visión

Melodix permite a un usuario autenticado buscar música en un catálogo amplio, reproducir pistas con controles rápidos (play / pause / next / prev), guardar playlists y favoritos, y desbloquear el uso freemium viendo un anuncio simulado válido durante 24 horas.

La UX prioriza play/next con poca fricción (cola + prefetch); la implementación usa únicamente APIs oficiales de YouTube (Data API + IFrame Player) y Supabase.

---

## Fuera de alcance (MVP)

- Wrapper, scraping o extracción no oficial de YouTube Music
- AdMob / pagos reales
- Deezer como fuente de audio o metadatos
- Publicación en stores
- iOS como target principal (Android primero)

---

## Requisitos EARS (alto nivel)

### Identidad

- **WHEN** el usuario introduce email y contraseña válidos en registro, **THE SYSTEM SHALL** crear cuenta en Supabase Auth y un perfil asociado.
- **WHEN** el usuario inicia sesión con credenciales correctas, **THE SYSTEM SHALL** restaurar sesión y permitir acceso a pantallas autenticadas.
- **WHEN** el usuario cierra sesión, **THE SYSTEM SHALL** invalidar la sesión local y exigir login de nuevo.

### Gate freemium 24 h

- **IF** el usuario no tiene `last_ad_watched_at` válido en las últimas 24 h, **THEN THE SYSTEM SHALL** bloquear el acceso a reproducción/biblioteca protegida y mostrar el flujo de anuncio.
- **WHEN** el usuario completa el vídeo de anuncio simulado, **THE SYSTEM SHALL** persistir `last_ad_watched_at` en el servidor y conceder acceso durante 24 h.
- **WHILE** el acceso freemium esté vigente, **THE SYSTEM SHALL** permitir búsqueda, reproducción y gestión de biblioteca según el resto de requisitos.

### Búsqueda

- **WHEN** el usuario envía una consulta de búsqueda no vacía, **THE SYSTEM SHALL** devolver resultados de YouTube Data API v3 a través de una Edge Function (sin exponer la API key en el cliente).
- **WHEN** la API falle o se agote cuota, **THE SYSTEM SHALL** mostrar un estado de error comprensible sin crashear.

### Reproducción

- **WHEN** el usuario selecciona un resultado con `videoId`, **THE SYSTEM SHALL** reproducirlo en el IFrame Player oficial de YouTube.
- **WHEN** el usuario pulsa next/prev y hay elementos en la cola/historial, **THE SYSTEM SHALL** cambiar al `videoId` correspondiente sin requerir una nueva búsqueda.
- **WHILE** haya una pista activa, **THE SYSTEM SHALL** mostrar un mini-player persistente con controles básicos.
- **THE SYSTEM SHALL** mantener el player embebido con tamaño visible conforme a las políticas de embed de YouTube.

### Biblioteca

- **WHEN** el usuario crea una playlist con nombre no vacío, **THE SYSTEM SHALL** persistirla en Supabase asociada a su usuario.
- **WHEN** el usuario añade o quita un ítem de playlist, **THE SYSTEM SHALL** sincronizar el cambio en servidor.
- **WHEN** el usuario marca/desmarca favorito, **THE SYSTEM SHALL** persistir el like y reflejarlo en la UI.
- **WHEN** el usuario reproduce una playlist, **THE SYSTEM SHALL** cargar sus ítems en la cola del player en orden.

### UX / producto

- **THE SYSTEM SHALL** presentar la UI principal en español, tema oscuro con acento rojo de marca Melodix.
- **THE SYSTEM SHALL** usar el logo oficial en splash/branding.

### Seguridad

- **THE SYSTEM SHALL NOT** incluir la clave de YouTube Data API en el cliente.
- **THE SYSTEM SHALL** aplicar RLS para que un usuario solo lea/escriba sus propios datos de perfil, playlists y favoritos.
- **THE SYSTEM SHALL NOT** implementar extracción no oficial de streams de YouTube/YouTube Music.

---

## Criterios de aceptación del MVP (agregados)

1. Flujo demo: login → (anuncio si hace falta) → buscar → play → next → like → playlist.
2. Defensa oral puede explicar stack y límites legales con `docs/anteproyecto-cambios.md`.
3. Build Android documentada o generada (Fase 8).

---

## Trazabilidad a fases

Fuente de verdad del orden: `docs/plan-fases.md` (F0–F8; F1 = scaffold + design system).

| Requisito | Fase |
|-----------|------|
| Scaffold + tokens + shell | 1 |
| Auth / perfiles / RLS | 2 |
| Gate anuncio | 3 |
| Player + cola | 4 |
| Búsqueda | 5 |
| Playlists + favoritos | 6 |
| UI home/perfil / motion | 7 |
| Tests + EAS + README | 8 |
