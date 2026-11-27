# Spec 008 — Hardening / cierre MVP

**Estado:** implementada (Fase 8)  
**Fase relacionada:** 8  
**Idioma:** español (EARS)

---

## Objetivo

Dejar el prototipo **defendible y operable**: README reproducible, checklist de QA/defensa, EAS Android preview documentado, tests mínimos de lógica pura, docs de cierre (MEMORY / plan) y sin secretos en el árbol.

---

## Alcance

| Incluye | Excluye |
|---------|---------|
| README en español (setup, secretos, scripts, límites IFrame) | Play Store pública |
| `docs/qa-checklist.md` (flujos + defensa) | CI complejo / Detox |
| `eas.json` + `android.package` listos para preview | Exigir build cloud sin `eas login` |
| Jest unitario de `ad-gate` + `player-queue` | AdMob, scrapers, nuevas features de producto |
| Sync MEMORY / plan-fases / AGENTS | Reescribir PDF/PPTX |

---

## Requisitos EARS

### Documentación

- **WHEN** un tercero clone el repo, **THE SYSTEM SHALL** disponer de un README que explique producto, stack, `.env`, secret YouTube, scripts y limitaciones del player IFrame.
- **THE SYSTEM SHALL** exponer un checklist de QA/defensa con flujos registro → logout (incl. búsqueda condicionada a API key).

### Build

- **THE SYSTEM SHALL** incluir configuración EAS (`eas.json`) y `android.package` suficientes para `eas build -p android --profile preview` tras `eas login`.
- **IF** no hay cuenta Expo del usuario, **THEN THE SYSTEM SHALL** documentar los comandos sin fallar el cierre de fase.

### Tests

- **THE SYSTEM SHALL** ejecutar unit tests de lógica pura del gate 24 h y de next/prev/prefetch de cola (`npm test`).
- **THE SYSTEM SHALL** mantener smoke E2E como checklist manual (no Detox obligatorio).

### Seguridad documental

- **THE SYSTEM SHALL NOT** incluir API keys, `service_role` ni `.env` reales en el repositorio.
- **THE SYSTEM SHALL** mantener `.gitignore` cubriendo `.env`, secretos locales y artefactos nativos sensibles.

---

## DoD (F8)

- [x] README permite setup sin secretos en el repo.
- [x] Checklist QA/defensa creado.
- [x] EAS config + comandos documentados (build cloud opcional tras login).
- [x] Unit tests gate + cola; `npm test` / `tsc --noEmit` OK.
- [x] MEMORY = MVP listo para defensa; plan-fases F8 DONE; AGENTS actualizado.
- [x] Nada 🚫; sin secretos en git.
