# Constitución Melodix

Principios cortos y vinculantes para agentes y humanos. Si un cambio choca con esto, primero se actualiza la constitución (con acuerdo del usuario) y luego el código.

---

## 1. Producto

Melodix es una app móvil **freemium** de escucha musical: búsqueda amplia, reproducción fluida (play / next / prev), playlists, favoritos y acceso tras ver un anuncio simulado cada 24 h.

UX propia: reproducción fluida (play/next con cola/prefetch) y catálogo amplio vía APIs oficiales de YouTube.

---

## 2. Stack (MVP)

| Capa | Tecnología |
|------|------------|
| App | **Flutter 3.x**, Dart, Riverpod, go_router |
| Backend | Supabase (Auth, Postgres, RLS, Edge Functions) |
| Búsqueda | YouTube Data API v3 (solo vía servidor / EF `youtube-search`) |
| Repro | YouTube IFrame Player oficial (WebView / paquete embed) |
| Covers / charts | Deezer HTTP público (sin audio full) |
| Cola | Estado cliente (Riverpod) + prefetch del siguiente `videoId` |
| Branding | Logo en `assets/branding/melodix-logo.png`; UI dark + acento `#e11d2e` |

---

## 3. Idiomas

- **Documentación y UI:** español.
- **Código** (identificadores, commits técnicos): inglés.
- Specs EARS y notas de decisión: español claro y verificable.

---

## 4. Límites

### ✅ Permitido

- YouTube Data API v3 para búsqueda y metadatos de vídeo.
- IFrame / WebView oficial de YouTube para reproducir por `videoId`.
- Cola, prefetch y mini-player propios encima del embed.
- Supabase Auth, playlists, favoritos, gate 24 h con vídeo simulado.
- Deezer para portadas/charts/metadata.
- Skills Flutter en `.agents/skills/`.

### ⚠ Con cuidado

- Cuotas y billing de Google Cloud / YouTube Data API.
- Player **visible** (mínimo de viewport según políticas de embed).
- Claves solo en secretos de servidor / `.env` local no commiteado.
- Dependencias nuevas: pedir aprobación si no están en el plan de fase.

### 🚫 Prohibido

- Scraping, innertube, yt-dlp, extractores o wrappers ocultos sobre YouTube / YouTube Music.
- Eludir DRM, ToS o políticas de embed (p. ej. player invisible “solo audio”).
- Poner la API key de YouTube en el cliente.
- AdMob / pagos reales en MVP.
- Scaffold o features fuera de la fase activa sin acuerdo.
- Reescribir el PDF/PPTX binario del anteproyecto; los cambios van en `docs/anteproyecto-cambios.md`.
- Commitear `service_role`, secretos o `.env` con claves reales.

---

## 5. Proceso

- Una fase a la vez (`docs/plan-fases.md`).
- Actualizar `MEMORY.md` al cerrar fase o decisión.
- DoD de la fase antes de pasar a la siguiente.
