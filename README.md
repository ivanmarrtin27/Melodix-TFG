<p align="center">
  <img src="assets/branding/melodix-logo.png" alt="Melodix" width="120" height="120" />
</p>

# Melodix

**App móvil freemium de escucha musical** (prototipo académico / **TFG**). Busca en un catálogo amplio, reproduce con controles rápidos, gestiona playlists y favoritos, y desbloquea el uso tras un anuncio simulado válido **24 horas**.

La reproducción usa el **IFrame Player oficial de YouTube** (sin scraping ni extractores). La búsqueda usa **YouTube Data API v3** solo en servidor (Edge Function). Auth, perfiles, gate y biblioteca viven en **Supabase**.

> **Estado:** infra MVP **F0–F8 DONE** · UI en reconstrucción (**UI-2 Home DONE**; siguiente = Search)  
> **Marca:** dark + acento `#e11d2e` · logo en `assets/branding/melodix-logo.png`

---

## Documentación

Repositorio de Melodix con acceso a la documentación y la presentación del anteproyecto (estilo [Melodix-App](https://github.com/ivanmarrtin27/Melodix-App)).

| Recurso | Archivo |
|---------|---------|
| **Documentación** | [`docs/anteproyecto/Melodix-Documentacion.pdf`](docs/anteproyecto/Melodix-Documentacion.pdf) |
| **Anteproyecto** | [`docs/anteproyecto/Melodix-AnteProyecto.pdf`](docs/anteproyecto/Melodix-AnteProyecto.pdf) |
| **Presentación** | [`docs/anteproyecto/Melodix-Presentacion.pptx`](docs/anteproyecto/Melodix-Presentacion.pptx) |
| Cambios vs. anteproyecto (MD) | [`docs/anteproyecto-cambios.md`](docs/anteproyecto-cambios.md) |

---

## Qué es (y qué no es)

| Es | No es |
|----|-------|
| App Expo / React Native operativa (Auth, gate, player, Home) | Un producto cerrado para producción masiva |
| Prototipo TFG con docs y presentación en el repo | Un dump descartable |
| Reproducción vía **YouTube IFrame oficial** | Scraping, innertube, yt-dlp o audio-only oculto |
| Búsqueda con Data API v3 **solo en servidor** | API key YouTube en el cliente Expo |

---

## Stack MVP

| Capa | Tecnología |
|------|------------|
| App | Expo SDK 58, TypeScript, Expo Router, NativeWind 4.2.7 |
| Backend | Supabase (Auth, Postgres, RLS, Edge Functions) |
| Búsqueda | YouTube Data API v3 → Edge Function `youtube-search` |
| Metadata / covers | Deezer (solo portadas y metadatos; no audio full) |
| Repro | `react-native-youtube-iframe` + `react-native-webview` |
| Cola | Zustand + lógica pura en `lib/player-queue.ts` |
| Freemium | Anuncio simulado ~20 s + RPC `mark_ad_watched` |
| Branding | Dark + acento `#e11d2e` · tipografía Outfit |

---

## Requisitos

- Node.js LTS + npm
- Cuenta [Supabase](https://supabase.com)
- Expo Go / emulador Android (desarrollo)
- Opcional: cuenta [Expo](https://expo.dev) para EAS Build
- Opcional: API key YouTube Data API v3 (búsqueda real)

## Setup rápido

```bash
npm install
cp .env.example .env
# Edita .env con URL + anon/publishable key de Supabase
npx expo start
```

### Variables de entorno (cliente)

Solo claves **públicas** de Supabase en `.env` (nunca `service_role` ni `YOUTUBE_API_KEY`):

```env
EXPO_PUBLIC_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
EXPO_PUBLIC_SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY
```

`.env`, claves de API y secretos quedan fuera del repo (ver `.gitignore`).

### Supabase (migraciones + función)

```bash
# Opcional CLI
supabase login
supabase link --project-ref dcbpqkabfkcodwakgykl
supabase db push
# Migraciones: profiles, ad_gate_rpc, playlists_favorites

supabase functions deploy youtube-search
```

### Secret YouTube (solo servidor)

```bash
# Crear clave en Google Cloud → YouTube Data API v3 habilitada
supabase secrets set YOUTUBE_API_KEY=tu_clave
```

**Nunca** pongas `YOUTUBE_API_KEY` en `.env` de Expo ni en el repo. Sin este secret, la UI de Buscar muestra error de misconfig; el resto del MVP (Home, auth, gate, demos) sigue usable.

### Auth en Dashboard

Para desarrollo sin deep links: desactiva **Confirm email** en Authentication → Providers → Email.

---

## Scripts

```bash
npm start                 # Expo (Metro, LAN)
npm run start:tunnel      # Expo vía tunnel (Wi‑Fi de aula / iPhone)
npm run android           # Expo → Android
npm run ios               # Expo → iOS
npm run web               # Expo → web
npm run typecheck         # tsc --noEmit
npm test                  # Jest (lógica pura: gate + cola + resolve)
```

En iPhone con Expo Go: actualiza Expo Go (SDK 58), misma red o **tunnel**, y escanea el QR. Si LAN falla, usa `npm run start:tunnel` (requiere `npx expo login`).

## EAS Build (Android preview)

```bash
npm install -g eas-cli
eas login
eas build:configure       # primera vez → projectId en app.json
eas build -p android --profile preview
```

El perfil `preview` genera un **APK** de distribución interna. Detalle: [`docs/qa-checklist.md`](docs/qa-checklist.md).

---

## Estructura

```
Melodix-App-v0.1/
├── app/                 # Expo Router (tabs, auth, ad-gate, player)
├── components/          # UI (home, player, …)
├── lib/                 # Lógica pura (cola, gate, resolve, Deezer, Supabase)
├── stores/              # Zustand (player, library)
├── contexts/            # Auth
├── constants/           # Tokens de tema
├── supabase/            # Migraciones + Edge Function youtube-search
├── docs/                # Plan, specs, QA, anteproyecto
│   └── anteproyecto/    # PDF + presentación
├── assets/branding/     # Logo Melodix
└── MEMORY.md            # Estado vivo del proyecto
```

---

## Estado del plan y UI

| Ámbito | Estado |
|--------|--------|
| Fases infra **F0–F8** | **DONE** |
| **UI-1** shell (tabs negro/rojo) | **DONE** |
| **UI-2** Home (urbano default + mini-player) | **DONE** |
| **UI-3…5** Search → Library → Profile → Player rico | Pendiente |
| Smoke QA / EAS | Pendientes humanos |

Plan: [`docs/plan-fases.md`](docs/plan-fases.md) · Reset UI: [`docs/ui-reset.md`](docs/ui-reset.md) · Estado vivo: [`MEMORY.md`](MEMORY.md).

### Flujo demo actual

1. Auth → **Continuar** (invitado) o registro/login.
2. Gate de anuncio (stub auto-OK en shell actual).
3. **Inicio:** novedades urbanas ES/LATAM → tap → resolve YouTube (título+artista).
4. Mini-player → `/player` (toggle Portada / Vídeo).
5. Buscar / Biblioteca / Perfil: stubs hasta las capas UI siguientes.

---

## Limitaciones legales / técnicas (player YouTube)

- Melodix usa el **embed oficial** (IFrame). El player debe ser **visible** (viewport mínimo ~200×200); no es “solo audio invisible”.
- **No** hay scraping, innertube, **yt-dlp** ni wrappers ocultos sobre YouTube Music.
- El embed puede mostrar anuncios o restricciones propias de YouTube.
- Cuotas de la Data API limitan búsquedas; la key vive solo en secretos de servidor.
- Cambios de políticas de Google pueden afectar al prototipo.

Más detalle: [`docs/anteproyecto-cambios.md`](docs/anteproyecto-cambios.md) y [`docs/constitution.md`](docs/constitution.md).

## Qué no entra en el MVP

- AdMob / IAP / monedas
- Scraping o extracción no oficial (yt-dlp, innertube, …)
- Publicación en Play Store / App Store
- Audio full de Deezer
- CI complejo / iOS como target principal

---

## Docs útiles

- [`AGENTS.md`](AGENTS.md) — contrato corto para humanos y agentes
- [`docs/constitution.md`](docs/constitution.md) — principios
- [`docs/plan-fases.md`](docs/plan-fases.md) — fases F0–F8
- [`docs/ui-reset.md`](docs/ui-reset.md) — reconstrucción UI por capas
- [`docs/specs/`](docs/specs/) — specs EARS por fase
- [`docs/qa-checklist.md`](docs/qa-checklist.md) — QA + defensa
- [`docs/anteproyecto/`](docs/anteproyecto/) — PDF y presentación

---

## Licencia / uso académico

Proyecto personal académico (**TFG**). El código se publica como referencia de prototipo; respeta los términos de las APIs y servicios de terceros (YouTube, Supabase, Deezer) que uses en local.
