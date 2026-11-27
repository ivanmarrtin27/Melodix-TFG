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
| App | Expo, React Native, TypeScript, Expo Router, NativeWind |
| Backend | Supabase (Auth, Postgres, RLS, Edge Functions) |
| Búsqueda | YouTube Data API v3 (solo vía servidor) |
| Repro | YouTube IFrame Player oficial (`react-native-youtube-iframe` o equivalente) |
| Cola | Estado cliente (p. ej. Zustand) + prefetch del siguiente `videoId` |
| Branding | Logo en `assets/branding/melodix-logo.png`; UI dark + acento rojo |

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
- Skills RN en `.agents/skills/` al implementar.

### ⚠ Con cuidado

- Cuotas y billing de Google Cloud / YouTube Data API.
- Player **visible** (mínimo de viewport según políticas de embed).
- Claves solo en secretos de servidor / `.env` local no commiteado.
- Dependencias nuevas: pedir aprobación si no están en el plan de fase.

### 🚫 Prohibido

- Scraping, innertube, yt-dlp, extractores o wrappers ocultos sobre YouTube / YouTube Music.
- Eludir DRM, ToS o políticas de embed (p. ej. player invisible “solo audio”).
- Poner la API key de YouTube en el cliente.
- AdMob / pagos reales en MVP (documentar como futuro si hace falta).
- Scaffold o features fuera de la fase activa sin acuerdo.
- Reescribir el PDF/PPTX binario del anteproyecto; los cambios van en `docs/anteproyecto-cambios.md`.

---

## 5. Calidad y método (SDD)

1. **Spec antes de feature grande** (`docs/specs/…`): requisitos EARS verificables.
2. **Una fase a la vez** (`docs/plan-fases.md`); Definition of Done antes de pasar.
3. **MEMORY.md** se actualiza al cerrar cada fase o decisión.
4. **AGENTS.md** = contrato operativo del repo; mantenerlo corto.
5. Separar lógica pura (cola, gate, mapeo de resultados) de UI.
6. No “vibe coding”: el usuario dirige arquitectura y límites.
7. Preferir lo simple y defendible en anteproyecto académico.

---

## 6. Verificación mínima

Antes de dar una fase por cerrada:

- Cumple los criterios de hecho de esa fase.
- No introduce nada 🚫.
- Docs alineados (MEMORY + spec si aplica).
- Sin secretos en el árbol de git.
