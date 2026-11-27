# Checklist QA y defensa — Melodix

Usar antes de la demo oral / entrega. Marcar cada ítem al verificarlo en dispositivo (Expo Go o APK preview).

**Fecha base:** 2026-11-27 · **Plan MVP:** F0–F8 DONE · **Rebuild UI:** R0–R6 DONE (`docs/rebuild-desde-web.md`).

**Automatizado (R6):** `npm run typecheck` + `npm test` — OK en cierre rebuild. Smoke en dispositivo = este checklist (manual).

---

## 0. Precondiciones

- [ ] `.env` creado desde `.env.example` (URL + anon key; sin `service_role`)
- [ ] Dashboard Auth: Confirm email OFF (o deep links listos)
- [ ] `npm install` + `npx expo start` arranca sin crash
- [x] `npm run typecheck` OK *(verificado R6)*
- [x] `npm test` OK (unitarios gate + cola) *(verificado R6)*
- [ ] *(Opcional búsqueda)* `YOUTUBE_API_KEY` en `supabase secrets` *(humano: ya en proyecto melodix; revalidar en smoke)*
- [ ] *(Opcional APK)* `eas login` + `eas build -p android --profile preview`

---

## 1. Auth (+ guest)

| # | Flujo | OK |
|---|--------|----|
| 1.1 | Registro con email/password crea sesión y perfil | [ ] |
| 1.2 | Login con credenciales correctas entra a la app | [ ] |
| 1.3 | Login incorrecto muestra error usable | [ ] |
| 1.4 | Reiniciar app mantiene sesión (AsyncStorage) | [ ] |
| 1.5 | Logout vuelve a pantallas de auth | [ ] |
| 1.6 | «Ingresar sin iniciar sesión» → guest → tabs tras gate | [ ] |
| 1.7 | Auth UI estilo web (card glass / accent `#e11d2e`) | [ ] |

---

## 2. Gate anuncio 24 h

| # | Flujo | OK |
|---|--------|----|
| 2.1 | Usuario nuevo / sin acceso → pantalla de anuncio (no tabs de contenido) | [ ] |
| 2.2 | No se puede saltar el anuncio antes de ~20 s | [ ] |
| 2.3 | Al terminar → acceso a tabs; `last_ad_watched_at` en servidor | [ ] |
| 2.4 | Perfil muestra estado de acceso (tiempo restante o expirado) | [ ] |
| 2.5 | *(Simulación)* Tras expirar ventana → vuelve a pedir anuncio | [ ] |

---

## 3. Player (demos sin API key) + toggle

| # | Flujo | OK |
|---|--------|----|
| 3.1 | Desde Inicio, reproducir demo → mini-player visible | [ ] |
| 3.2 | Play / pause funcionan | [ ] |
| 3.3 | Next / prev cambian pista sin crash | [ ] |
| 3.4 | Abrir `/player` muestra embed ≥200×200 | [ ] |
| 3.5 | Embed YouTube siempre visible (no opacity/1px/off-screen) | [ ] |
| 3.6 | Toggle **portada ↔ vídeo** en `/player` cambia layout | [ ] |
| 3.7 | Modo portada: cover dominante + IFrame secundario ≥200 | [ ] |
| 3.8 | Modo vídeo: IFrame grande; audio sigue siendo el IFrame | [ ] |

---

## 4. Búsqueda (requiere `YOUTUBE_API_KEY`) + guest

| # | Flujo | OK |
|---|--------|----|
| 4.1 | Sin secret → mensaje de misconfig / error claro (no crash) | [ ] |
| 4.2 | Con secret → resultados tras debounce (~450 ms) | [ ] |
| 4.3 | Tap resultado → reproduce en cola (`playNow`) | [ ] |
| 4.4 | Error de red/cuota muestra copy usable | [ ] |
| 4.5 | **Guest** puede buscar y reproducir (sin CTA login en Buscar) | [ ] |
| 4.6 | Guest: like / add playlist pide cuenta (CTA usable) | [ ] |

Si no hay key: marcar 4.1 y anotar “pendiente humano” en defensa; demos de Inicio cubren player.

---

## 5. Favoritos y playlists

| # | Flujo | OK |
|---|--------|----|
| 5.1 | Like / unlike desde Buscar, mini-player o `/player` | [ ] |
| 5.2 | “Me gusta” lista pistas; reabrir app conserva favoritos | [ ] |
| 5.3 | Crear / renombrar / borrar playlist | [ ] |
| 5.4 | Añadir / quitar pista; reordenar ↑↓ | [ ] |
| 5.5 | Reproducir / aleatorio → cola del player | [ ] |

---

## 6. Home / perfil / shell web (rebuild)

| # | Flujo | OK |
|---|--------|----|
| 6.1 | Home: header/hero/accesos/recientes/novedades/artistas/top | [ ] |
| 6.2 | Empty states comprensibles (sin “TODO”) | [ ] |
| 6.3 | Tema dark + accent `#e11d2e` + logo coherente | [ ] |
| 6.4 | Motion ligera (entrada / press / mini-player / tab indicator) | [ ] |
| 6.5 | **Shell:** pill 4 tabs + indicator + mini encima + padding OK | [ ] |
| 6.6 | Safe area: scroll no queda bajo dock (con/sin cola) | [ ] |
| 6.7 | Profile: avatar + card gate + CTAs login/guest/salir | [ ] |
| 6.8 | Auth + Ad-gate look homogéneo con el resto (R5) | [ ] |

---

## 7. Seguridad / límites (revisión rápida)

| # | Comprobación | OK |
|---|--------------|----|
| 7.1 | `.env` y `YOUTUBE_API_KEY` no están en git | [ ] |
| 7.2 | Cliente solo usa anon + JWT (no `service_role`) | [ ] |
| 7.3 | No hay scrapers / yt-dlp / innertube en el repo | [ ] |
| 7.4 | No hay AdMob real en MVP | [ ] |

---

## 8. EAS (opcional hasta login Expo)

```bash
eas login
eas build:configure          # primera vez: projectId en app.json
eas build -p android --profile preview
```

- [ ] `eas.json` presente (perfiles development / preview / production)
- [ ] `app.json` tiene `android.package`
- [ ] Build preview documentado; APK descargable **o** comando verificado tras login

Sin cuenta Expo: config + este apartado cumplen DoD de F8.

---

## 9. Defensa oral (alineado a `docs/anteproyecto-cambios.md` §6)

Marcar al preparar diapositivas / memoria:

- [ ] Resumen / abstract (stack actual)
- [ ] Objetivos / alcance MVP
- [ ] Arquitectura (App → Supabase; Edge → Data API; App → IFrame)
- [ ] Modelo de datos + RLS
- [ ] Freemium 24 h (simulado, no AdMob)
- [ ] Player visible + limitaciones legales del embed
- [ ] Seguridad de claves (YouTube solo servidor)
- [ ] Riesgos (cuotas, ToS, ads de YouTube)
- [ ] Trabajo futuro (AdMob, iOS, Deezer metadatos…)
- [ ] Demo en vivo con este checklist (flujos 1–6)

Guion corto audio/UX: §3 de [`anteproyecto-cambios.md`](anteproyecto-cambios.md).

---

## Unit tests (automatizados)

```bash
npm test
```

Cubre lógica pura:

- `lib/ad-gate.ts` — ventana 24 h, expiración, formato restante
- `lib/player-queue.ts` — next/prev, prefetch, embed height

Smoke E2E completo = este checklist manual (no Detox en MVP).
