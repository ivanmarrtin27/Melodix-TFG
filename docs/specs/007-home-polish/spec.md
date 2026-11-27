# Spec 007 — Home / perfil / pulido UI

**Estado:** implementada (Fase 7)  
**Fase relacionada:** 7  
**Idioma:** español (EARS)

---

## Objetivo

Recorrido demo coherente: Home con saludo y accesos reales, Perfil con estado del gate 24 h claro, empty states útiles y 2–3 motions ligeras (sin ruido). Tema dark + rojo `#C41E20` + Outfit.

---

## Alcance

| Incluye | Excluye |
|---------|---------|
| Home: saludo por hora, Me gusta / playlists recientes, demos o cola | Tema claro, i18n multi-idioma |
| Perfil: avatar/iniciales, email, gate 24 h, logout | Onboarding largo |
| Empty / copy amigable en Home, Buscar, Biblioteca | Animaciones Skia / pesadas |
| Motion: fade/slide al montar, press en filas, aparición mini-player | EAS / Detox (F8) |

---

## Requisitos EARS

### Home

- **WHEN** el usuario abre Inicio, **THE SYSTEM SHALL** mostrar un saludo según la hora local (“Buenos días” / “Buenas tardes” / “Buenas noches”).
- **WHEN** hay favoritos o playlists, **THE SYSTEM SHALL** ofrecer accesos rápidos a “Me gusta” y hasta tres playlists recientes.
- **WHEN** la biblioteca está vacía, **THE SYSTEM SHALL** mostrar un empty state con orientación a Buscar / Biblioteca (sin “TODO”).
- **THE SYSTEM SHALL** seguir ofreciendo la cola de demostración (videoIds fijos) para demo sin API key.

### Perfil

- **WHEN** hay sesión, **THE SYSTEM SHALL** mostrar iniciales/avatar, email y estado legible del gate 24 h (activo con tiempo restante, o sin acceso).
- **WHEN** el usuario cierra sesión, **THE SYSTEM SHALL** invalidar la sesión (comportamiento F2).

### Motion

- **THE SYSTEM SHALL** aplicar al menos dos motions intencionales: entrada de secciones / listas y aparición del mini-player; feedback press en filas clave.
- **THE SYSTEM SHALL NOT** animar layout (width/height/margin) en cada frame; solo opacity / transform.

### Marca

- **THE SYSTEM SHALL** mantener tokens centralizados (dark + `#C41E20` + Outfit) sin hardcode de marca suelto en pantallas nuevas.

---

## DoD (F7)

- [x] Demo sin pantallas “TODO” rotas en el flujo login → gate → home/buscar → play → biblioteca.
- [x] UI coherente dark + rojo + logo.
- [x] ≥2–3 motions ligeras.
- [x] Spec + MEMORY + plan-fases actualizados; `tsc --noEmit` OK.
