# Migración Melodix → Flutter

Análisis operativo (español). **No** sustituye el código React Native todavía: el repo Expo permanece como referencia hasta completar el port.

**Fecha:** 2026-11-28  
**Decisión:** migrar el cliente móvil a **Flutter**. **Android primero** (Play Store / APK); **iOS después**.  
**Backend:** sin cambio de producto — Supabase + Edge Function YouTube + Deezer covers + anuncio simulado 24 h.

---

## 1. Por qué Flutter

| Motivo | Detalle |
|--------|---------|
| Target de defensa / entrega | Android como plataforma principal del TFG; Flutter genera APK/AAB nativos con tooling estable |
| Un codebase, dos OS | Misma app Dart para Android ahora e iOS más adelante, sin depender de Expo Go en aula |
| UX nativa | Material / widgets propios; menos fricción con políticas de tiendas que un wrapper web |
| Stack TFG habitual | Flutter + Supabase es un combo defendible y documentado en muchos TFG |
| Continuidad de producto | Auth, gate, Home urbano, IFrame YouTube, Deezer covers y biblioteca **no cambian de visión** |

**Qué no cambia:** APIs oficiales (YouTube Data API + IFrame), key solo en servidor, sin scraping/yt-dlp, freemium con vídeo simulado + 24 h, identidad dark + `#e11d2e`.

**Qué sí cambia:** el **cliente** pasa de Expo/React Native a Flutter. El código RN queda en el repo como referencia de lógica y UX hasta que el port lo cubra.

---

## 2. Mapa React Native → Flutter

Leyenda:

- **1:1 lógica** — portar algoritmos / contratos casi literal (Dart); tests unitarios fáciles
- **Reescribir shell** — misma API/comportamiento, otra API de plataforma
- **Reescribir UI** — widgets nuevos; copiar layout/tokens, no JSX

| Área | En RN (referencia) | En Flutter | Tipo de port |
|------|--------------------|------------|--------------|
| **Supabase backend** | Migraciones, RLS, RPC `mark_ad_watched`, EF `youtube-search` | **Reutilizar tal cual** (mismo proyecto `melodix`) | 1:1 infra (sin tocar o mínimo) |
| **Auth email/password** | `AuthContext` + `lib/supabase.ts` + pantallas login/register | `supabase_flutter` + provider de sesión | Reescribir shell; flujo igual |
| **Modo invitado** | `lib/guest-storage.ts` (AsyncStorage) + flag local | `shared_preferences` / `flutter_secure_storage` solo si hace falta | 1:1 lógica; reescribir storage |
| **Ad-gate 24 h** | `lib/ad-gate.ts` (puro) + pantalla `(ad-gate)` + RPC | Misma lógica pura en Dart + pantalla + RPC | **1:1 lógica**; UI reescrita |
| **Home urbano** | `lib/home-catalog.ts`, `home-brand.ts`, `deezer.ts`, UI Home | Mismos seeds/queries/rank; UI con `ListView`/`CustomScrollView` | **1:1 datos/rank**; UI reescrita |
| **Deezer covers/charts** | HTTP público Deezer (sin audio full) | `http` / `dio` mismos endpoints | **1:1 contrato API** |
| **Búsqueda YouTube** | `lib/youtube-search.ts` → `supabase.functions.invoke` | Cliente Supabase Functions + mapeo a `Track` | 1:1 contrato; reescribir cliente |
| **Resolve título+artista** | `resolve-match.ts`, `resolve-playback.ts` | Port scoring + pick best match | **1:1 lógica** |
| **Cola / prefetch** | `lib/player-queue.ts` + Zustand | Riverpod/Bloc + funciones puras Dart | **1:1 lógica**; estado reescrito |
| **Player YouTube IFrame** | `react-native-youtube-iframe` + WebView, host único ≥200×200 | `youtube_player_iframe` (o WebView + embed oficial) | Reescribir integración; **misma política** (visible, un host) |
| **Mini-player + full** | Tabs + overlay / ruta `player` | Shell + `go_router` + overlay persistente | Reescribir UI; UX a portar |
| **Library** | `lib/library.ts` + schema favorites/playlists | Mismos CRUD Supabase | **1:1 API datos**; UI reescrita |
| **Tabs** | Expo Router `(tabs)` Inicio/Buscar/Biblioteca/Perfil | `go_router` + `NavigationBar` / scaffold | Reescribir navegación |
| **Tokens / marca** | `constants/theme.ts`, NativeWind, Outfit | `ThemeData` + fuentes (`google_fonts` o assets) | Reescribir; mismos valores |
| **Tests unitarios** | Jest sobre gate/cola/resolve | `flutter_test` / `test` sobre las mismas reglas | Portar casos |

### Portar primero (alto ROI)

1. Constantes y lógica pura: `ad-gate`, `player-queue`, `resolve-match`, `greeting`, `home-brand`, mensajes de error auth/search.  
2. Contratos HTTP: Deezer + invoke `youtube-search`.  
3. Schema Supabase (ya desplegado).  
4. Specs UX: Home urbano, tabs, mini-player, toggle cover|vídeo.

### Reescribir sí o sí

- Toda la capa de widgets / navegación / estado React.  
- Integración WebView/IFrame (paquete distinto).  
- Persistencia local (AsyncStorage → prefs).  
- Build/distribución (EAS → Flutter + Play Console / `flutter build apk`).

### No portar

- yt-dlp / streamFallback (Melodix-Web).  
- Dependencias Expo-only.  
- Cualquier truco de IFrame oculto / 1 px.

---

## 3. Stack Flutter propuesto

| Capa | Propuesta | Notas |
|------|-----------|--------|
| SDK | **Flutter 3.x** + Dart 3 | Android como target de CI/demo |
| Estado | **Riverpod** (preferido) o Bloc | Riverpod: menos boilerplate para stores tipo player/auth; Bloc OK si el tribunal espera patrón “clásico” |
| Rutas | **go_router** | Auth redirect, ad-gate, tabs, player full |
| Backend | **supabase_flutter** | Auth, Postgres, RPC, Functions |
| Player | **youtube_player_iframe** (+ webview si hace falta) | Embed oficial; viewport ≥ ~200×200 |
| HTTP | `http` o `dio` | Deezer + llamadas auxiliares |
| Imágenes | `cached_network_image` | Covers Deezer / thumbs YT |
| Local | `shared_preferences` | Guest + timestamps guest |
| UI | Material 3 custom + tokens Melodix | Dark `#0a0a0a` / cards `#181818` / accent `#e11d2e` |
| Tests | `flutter_test` | Gate, cola, match |
| Distribución | `flutter build apk` / App Bundle | Preview interna antes de Play |

**Backend sin cambio:** proyecto Supabase `dcbpqkabfkcodwakgykl`, migraciones en `supabase/migrations/`, secret `YOUTUBE_API_KEY` solo en Edge Functions.

---

## 4. Fases de migración (Android-first)

| Fase | Objetivo | DoD breve |
|------|----------|-----------|
| **F0 Docs** | Este análisis + `anteproyecto-cambios` + README Drive + MEMORY | Docs coherentes; RN intacto |
| **F1 Scaffold** | App Flutter mínima (`melodix_flutter/` o repo hermano), tema dark/rojo, logo, 4 tabs stub | `flutter run` en emulador/dispositivo Android |
| **F2 Auth + guest** | Login/registro/invitado + sesión Supabase | Mismos flujos que RN |
| **F3 Ad-gate** | Lógica 24 h + RPC + pantalla anuncio simulado | Gate bloquea/permite como en RN |
| **F4 Home urbano** | Catálogo Deezer + seeds + resolve YT al tap | Paridad funcional Home RN |
| **F5 Player** | IFrame oficial + cola + mini/full + toggle cover\|vídeo | Un solo host; tamaño legal |
| **F6 Search** | Invoke EF + lista resultados + play | Sin key en cliente |
| **F7 Library** | Favoritos + playlists (CRUD) | RLS por owner |
| **F8 Profile + polish** | Perfil, logout, copy español, APK preview | Listo para smoke Android |
| **F9 iOS (después)** | Ajustes Apple, firma, IFrame en WKWebView | Solo cuando Android esté estable |

Regla: **una fase a la vez**. No borrar el árbol Expo hasta que F5–F7 cubran el núcleo demo.

---

## 5. Riesgos

| Riesgo | Mitigación / cómo hablarlo |
|--------|----------------------------|
| **YouTube embed en Flutter** | Usar paquetes de IFrame oficial; player **visible**; no audio-only oculto |
| **Políticas Play Store** | Declarar uso de YouTube; no engañar al usuario; cumplir políticas de contenido/anuncios; privacy policy si se publica |
| **Cuotas Data API** | Key en servidor; debounce; caché ligera en UI |
| **Doble mantenimiento RN + Flutter** | RN = referencia read-only tras F1; no features nuevas en Expo salvo bugs críticos de docs |
| **Diferencias WebView Android/iOS** | Validar IFrame primero en Android; iOS en F9 |
| **Anuncio Melodix simulado** | No es AdMob; explicar freemium académico; AdMob = post-MVP |
| **ToS YouTube** | Sin scraping; sin descargar audio; embed oficial |

---

## 6. Relación con otros docs

- Cambios memoria/PPT: [`anteproyecto-cambios.md`](anteproyecto-cambios.md)  
- Texto listo para pegar: [`anteproyecto-texto-sugerido.md`](anteproyecto-texto-sugerido.md)  
- Análisis web (UX): [`melodix-web-analisis.md`](melodix-web-analisis.md) — sigue válido como referencia de producto; el cliente objetivo pasa a Flutter  
- Estado vivo: [`../MEMORY.md`](../MEMORY.md)

---

## 7. Siguiente paso concreto

Cuando el usuario confirme: **F1 scaffold Flutter** (app vacía con tema Melodix + tabs stub + enlace a Supabase env), sin portar player todavía.
