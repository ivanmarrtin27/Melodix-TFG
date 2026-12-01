# Checklist QA y defensa — Melodix (Flutter)

Usar antes de la demo oral / entrega. Marcar cada ítem al verificarlo en emulador Android / dispositivo / APK.

**Cliente:** `melodix_flutter/` · **Backend:** Supabase proyecto `melodix`.

---

## 0. Precondiciones

- [ ] `melodix_flutter/.env` desde `.env.example` (URL + publishable/anon; sin `service_role`)
- [ ] Dashboard Auth: Confirm email OFF (o deep links listos)
- [ ] `cd melodix_flutter && flutter pub get` OK
- [ ] `flutter analyze` sin errores
- [ ] `flutter test` OK
- [ ] `YOUTUBE_API_KEY` en `supabase secrets` (humano)
- [ ] EF `youtube-search` desplegada

---

## 1. Auth (+ guest) — F2+

| # | Flujo | OK |
|---|--------|----|
| 1.1 | Arranque sin sesión → pantalla auth Melodix | [ ] |
| 1.2 | Continuar con Google → shell (tras OAuth configurado) | [ ] |
| 1.3 | Guest → tabs; reinicio mantiene guest | [ ] |
| 1.4 | Perfil → Cerrar sesión / salir guest → auth | [ ] |
| 1.5 | Apple visible solo en iOS | [ ] |
| 1.6 | Sin pantalla email/password | [ ] |

---

## 2. Gate anuncio 24 h — F3+

| # | Flujo | OK |
|---|--------|----|
| 2.1 | Sin timestamp válido → pantalla anuncio | [ ] |
| 2.2 | Completar anuncio simulado → `mark_ad_watched` | [ ] |
| 2.3 | Acceso válido ~24 h | [ ] |
| 2.4 | Tras 24 h vuelve a pedir anuncio | [ ] |

---

## 3. API música / Home / Search (F1 smoke + F4–F6)

| # | Flujo | OK |
|---|--------|----|
| 3.1 | Home carga catálogo Deezer (covers) | [ ] |
| 3.2 | Tap pista → resolve YouTube (`videoId`) sin demos ajenas | [ ] |
| 3.3 | Buscar invoca EF `youtube-search` (sin key en cliente) | [ ] |
| 3.4 | Mensajes de error de cuota / red usables | [ ] |

---

## 4. Player — F5+

| # | Flujo | OK |
|---|--------|----|
| 4.1 | IFrame oficial visible ≥ ~200×200 | [ ] |
| 4.2 | Play / pause / next / prev | [ ] |
| 4.3 | Mini-player + full player | [ ] |
| 4.4 | Toggle cover \| video | [ ] |
| 4.5 | Sin scraping / yt-dlp / audio-only ilegal | [ ] |

---

## 5. Biblioteca — F7+

| # | Flujo | OK |
|---|--------|----|
| 5.1 | Favoritos add/remove (JWT + RLS) | [ ] |
| 5.2 | Crear / editar / borrar playlist | [ ] |
| 5.3 | Guest: límites claros o bloqueo UX | [ ] |

---

## 6. Defensa oral (recordatorios)

- Stack: Flutter + Supabase + Data API (servidor) + IFrame oficial + Deezer covers.
- Freemium: anuncio simulado 24 h (no AdMob en MVP).
- Key YouTube nunca en el cliente.
- Android-first; iOS después.
