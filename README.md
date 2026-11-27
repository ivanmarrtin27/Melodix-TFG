# Melodix

App móvil **freemium** de escucha musical (prototipo académico / MVP). Busca en un catálogo amplio, reproduce con controles rápidos (play / pause / next / prev), gestiona playlists y favoritos, y desbloquea el uso tras un anuncio simulado válido **24 horas**.

La reproducción usa el **IFrame Player oficial de YouTube** (no scraping ni extractores). La búsqueda usa **YouTube Data API v3** solo en servidor (Edge Function). Auth, perfiles, gate y biblioteca viven en **Supabase**.

## Stack MVP

| Capa | Tecnología |
|------|------------|
| App | Expo SDK 58, TypeScript, Expo Router, NativeWind 4.2.7 |
| Backend | Supabase (Auth, Postgres, RLS, Edge Functions) |
| Búsqueda | YouTube Data API v3 → Edge Function `youtube-search` |
| Repro | `react-native-youtube-iframe` + `react-native-webview` |
| Cola | Zustand + lógica pura en `lib/player-queue.ts` |
| Freemium | Anuncio simulado ~20 s + RPC `mark_ad_watched` |
| Branding | Dark + acento `#C41E20` · logo en `assets/branding/melodix-logo.png` |

## Requisitos

- Node.js LTS + npm
- Cuenta [Supabase](https://supabase.com) (proyecto ya referenciado en docs; o el tuyo)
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

**Nunca** pongas `YOUTUBE_API_KEY` en `.env` de Expo ni en el repo. Sin este secret, la UI de Buscar muestra error de misconfig; el resto del MVP (demos fijas, auth, gate, biblioteca) sigue usable.

### Auth en Dashboard

Para desarrollo sin deep links: desactiva **Confirm email** en Authentication → Providers → Email.

## Scripts

```bash
npm start                 # Expo (Metro, LAN)
npm run start:tunnel      # Expo vía tunnel (recomendado en Wi‑Fi de aula / iPhone)
npm run android           # Expo → Android
npm run ios               # Expo → iOS
npm run web               # Expo → web
npm run typecheck         # tsc --noEmit
npm test                  # Jest (lógica pura: gate + cola)
```

En iPhone con Expo Go: actualiza Expo Go (SDK 58), misma red o **tunnel**, y escanea el QR de la sesión activa. Si LAN falla (aislamiento de clientes en Wi‑Fi pública/aula), usa `npm run start:tunnel` (requiere `npx expo login`).

## EAS Build (Android preview)

Configuración lista: `eas.json` + `android.package` en `app.json`.

```bash
npm install -g eas-cli    # si no lo tienes
eas login                 # cuenta Expo del usuario
eas build:configure       # enlaza projectId la primera vez (escribe en app.json)
eas build -p android --profile preview
```

El perfil `preview` genera un **APK** de distribución interna. Si aún no hay cuenta Expo, la config del repo basta; el build cloud espera `eas login`.

Detalle y checklist: [`docs/qa-checklist.md`](docs/qa-checklist.md).

## Fases del plan

| Fase | Contenido | Estado |
|------|-----------|--------|
| 0 | Gobernanza y docs | DONE |
| 1 | Scaffold + design system | DONE |
| 2 | Auth + schema + RLS | DONE |
| 3 | Gate anuncio 24 h | DONE |
| 4 | Player IFrame + cola | DONE |
| 5 | Búsqueda (Edge Function) | DONE* (falta secret YouTube humano) |
| 6 | Playlists + favoritos | DONE |
| 7 | Home / perfil / motion | DONE |
| 8 | QA, EAS, README, defensa | DONE |

Plan completo: [`docs/plan-fases.md`](docs/plan-fases.md). Estado vivo: [`MEMORY.md`](MEMORY.md).

## Flujo demo

1. Registro / login (email + contraseña).
2. Anuncio simulado (~20 s) → acceso 24 h.
3. Inicio: demos fijas → play / next / prev.
4. Buscar (si hay `YOUTUBE_API_KEY`) → tap → cola.
5. Biblioteca: Me gusta, playlists CRUD, reproducir / aleatorio.
6. Perfil: estado del gate + logout.

Checklist manual: [`docs/qa-checklist.md`](docs/qa-checklist.md).

## Limitaciones legales / técnicas (player YouTube)

- Melodix usa el **embed oficial** (IFrame). El player debe ser **visible** (viewport mínimo ~200×200); no es “solo audio invisible”.
- No hay scraping, innertube, yt-dlp ni wrappers ocultos sobre YouTube Music.
- El embed puede mostrar anuncios o restricciones propias de YouTube.
- Cuotas de la Data API limitan búsquedas; la key vive solo en secretos de servidor.
- Cambios de políticas de Google pueden afectar al prototipo.

Más detalle: [`docs/anteproyecto-cambios.md`](docs/anteproyecto-cambios.md) y [`docs/constitution.md`](docs/constitution.md).

## Qué no entra en el MVP

- AdMob / IAP / monedas
- Scraping o extracción no oficial
- Publicación en Play Store / App Store
- Deezer como fuente
- CI complejo / iOS como target principal

## Docs útiles

- [`AGENTS.md`](AGENTS.md) — contrato corto para humanos y agentes
- [`docs/constitution.md`](docs/constitution.md) — principios
- [`docs/specs/`](docs/specs/) — specs EARS por fase
- [`docs/qa-checklist.md`](docs/qa-checklist.md) — QA + defensa
