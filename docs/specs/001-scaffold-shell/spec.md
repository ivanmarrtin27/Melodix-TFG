# Spec 001 — Scaffold + shell UI

**Estado:** implementada (Fase 1)  
**Fase relacionada:** 1  
**Idioma:** español (EARS)

---

## Objetivo

App Expo arrancable con design tokens dark/rojo Melodix, navegación por tabs y mini-player stub, sin backend.

---

## Rutas / tabs

| Ruta | Tab (UI) | Contenido F1 |
|------|----------|--------------|
| `/(tabs)/` (`index`) | Inicio | Branding + empty state |
| `/(tabs)/search` | Buscar | Stub empty state |
| `/(tabs)/library` | Biblioteca | Stub empty state |
| `/(tabs)/profile` | Perfil | Stub empty state |

Mini-player stub: visible encima de la tab bar en todas las tabs (`MelodixTabBar`).

---

## Requisitos EARS

- **WHEN** el usuario abre la app, **THE SYSTEM SHALL** mostrar splash con logo Melodix sobre fondo dark y cargar tipografía Outfit.
- **WHEN** el usuario pulsa una tab, **THE SYSTEM SHALL** navegar a la pantalla correspondiente sin crash.
- **WHILE** cualquier tab esté activa, **THE SYSTEM SHALL** mostrar el mini-player stub persistente encima de la tab bar.
- **THE SYSTEM SHALL** centralizar colores dark + acento rojo Melodix (`#C41E20`) en tokens (`constants/theme.ts` + `tailwind.config.js`), no hardcode suelto en cada pantalla.
- **THE SYSTEM SHALL NOT** incluir Supabase, Auth real, YouTube API/IFrame ni gate de anuncio en esta fase.

---

## DoD (trazabilidad Fase 1)

Ver checklist en `docs/plan-fases.md` § Fase 1.
