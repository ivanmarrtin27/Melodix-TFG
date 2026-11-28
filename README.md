<p align="center">
  <img src="assets/branding/melodix-logo.png" alt="Melodix" width="120" height="120" />
</p>

# Melodix

**App móvil freemium de escucha musical** (prototipo académico / **TFG**). Busca en un catálogo amplio, reproduce con controles rápidos, gestiona playlists y favoritos, y desbloquea el uso tras un anuncio simulado válido **24 horas**.

La reproducción usa el **IFrame Player oficial de YouTube** (sin scraping ni extractores). La búsqueda usa **YouTube Data API v3** solo en servidor (Edge Function). Auth, perfiles, gate y biblioteca viven en **Supabase**. El Home urbano usa **Deezer** para portadas y charts (sin audio full).

> **Estado:** migración a **Flutter** en curso (docs primero; Android-first) · prototipo **Expo / React Native** en este repo como **referencia** hasta el port  
> **Marca:** dark + acento `#e11d2e` · logo en `assets/branding/melodix-logo.png`  
> Análisis: [`docs/migracion-flutter.md`](docs/migracion-flutter.md)

---

## Documentación y presentación

Estilo [Melodix-App](https://github.com/ivanmarrtin27/Melodix-App): enlaces preferidos en **Google Drive (cualquier persona con el enlace → Lector)**. Sustituye los placeholders por tus URLs reales.

| Recurso | Enlace |
|---------|--------|
| **Documentación** (Drive, lector) | `TU_ENLACE_DRIVE_DOCUMENTACION` |
| **Presentación** (Drive, lector) | `TU_ENLACE_DRIVE_PRESENTACION` |
| Copias en el repo (si existen) | [`docs/anteproyecto/`](docs/anteproyecto/) |
| Cambios vs. anteproyecto (MD) | [`docs/anteproyecto-cambios.md`](docs/anteproyecto-cambios.md) |
| Texto sugerido memoria/PPT | [`docs/anteproyecto-texto-sugerido.md`](docs/anteproyecto-texto-sugerido.md) |
| Migración Flutter | [`docs/migracion-flutter.md`](docs/migracion-flutter.md) |

### Cómo crear el enlace Drive en modo lector

1. Sube el PDF / PPTX a Google Drive.  
2. Clic derecho → **Compartir** → **Acceso general** → **Cualquier persona con el enlace**.  
3. Rol: **Lector** (Viewer).  
4. Copia el enlace y pégalo arriba sustituyendo `TU_ENLACE_DRIVE_DOCUMENTACION` / `TU_ENLACE_DRIVE_PRESENTACION`.

Hasta que pases las URLs, los ficheros locales en `docs/anteproyecto/` siguen disponibles en el clon del repo.

---

## Qué es (y qué no es)

| Es | No es |
|----|-------|
| Prototipo TFG con docs y presentación (Drive + repo) | Un producto cerrado para producción masiva |
| Cliente objetivo: **Flutter** (Android primero) | Un dump descartable |
| Prototipo Expo/RN **de referencia** en este repo | El stack final de defensa (pasa a Flutter) |
| Reproducción vía **YouTube IFrame oficial** | Scraping, innertube, yt-dlp o audio-only oculto |
| Búsqueda con Data API v3 **solo en servidor** | API key YouTube en el cliente |

---

## Stack (producto)

| Capa | Tecnología |
|------|------------|
| App (destino) | **Flutter 3.x** · Android-first · iOS después |
| App (referencia actual) | Expo SDK 58 / React Native (este árbol) |
| Backend | Supabase (Auth, Postgres, RLS, Edge Functions) |
| Búsqueda | YouTube Data API v3 → Edge Function `youtube-search` |
| Metadata / covers | Deezer (portadas y charts; no audio full) |
| Repro | IFrame Player oficial de YouTube |
| Freemium | Anuncio simulado ~20 s + RPC `mark_ad_watched` |
| Branding | Dark + acento `#e11d2e` |

Detalle del port: [`docs/migracion-flutter.md`](docs/migracion-flutter.md).

---

## Requisitos (prototipo RN de referencia)

Mientras el scaffold Flutter no esté creado, puedes ejecutar el prototipo Expo:

- Node.js LTS + npm
- Cuenta [Supabase](https://supabase.com)
- Expo Go / emulador Android
- Opcional: API key YouTube Data API v3 (búsqueda real)

### Setup rápido (referencia RN)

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
supabase login
supabase link --project-ref dcbpqkabfkcodwakgykl
supabase db push
supabase functions deploy youtube-search
supabase secrets set YOUTUBE_API_KEY=tu_clave
```

**Nunca** pongas `YOUTUBE_API_KEY` en el cliente ni en el repo.

---

## Estructura

```
Melodix-App-v0.1/
├── app/                 # Expo Router (referencia RN)
├── components/          # UI RN (referencia)
├── lib/                 # Lógica pura a portar (gate, cola, Deezer, resolve…)
├── supabase/            # Migraciones + Edge Function (compartido con Flutter)
├── docs/                # Plan, migración Flutter, anteproyecto
│   ├── migracion-flutter.md
│   ├── anteproyecto-cambios.md
│   └── anteproyecto/    # PDF + presentación (copias locales)
├── assets/branding/     # Logo Melodix
└── MEMORY.md            # Estado vivo del proyecto
```

---

## Limitaciones legales / técnicas (player YouTube)

- Melodix usa el **embed oficial** (IFrame). El player debe ser **visible** (viewport mínimo ~200×200); no es “solo audio invisible”.
- **No** hay scraping, innertube, **yt-dlp** ni wrappers ocultos sobre YouTube Music.
- El embed puede mostrar anuncios o restricciones propias de YouTube.
- Cuotas de la Data API limitan búsquedas; la key vive solo en secretos de servidor.
- Android-first: publicar en Play Store exige cumplir políticas de Google y de terceros.

Más detalle: [`docs/anteproyecto-cambios.md`](docs/anteproyecto-cambios.md), [`docs/migracion-flutter.md`](docs/migracion-flutter.md) y [`docs/constitution.md`](docs/constitution.md).

## Qué no entra en el MVP

- AdMob / IAP / monedas
- Scraping o extracción no oficial (yt-dlp, innertube, …)
- Audio full de Deezer
- iOS como target principal (va **después** de Android)
- Borrar el prototipo RN antes de tener paridad Flutter

---

## Docs útiles

- [`AGENTS.md`](AGENTS.md) — contrato corto para humanos y agentes
- [`MEMORY.md`](MEMORY.md) — estado vivo
- [`docs/migracion-flutter.md`](docs/migracion-flutter.md) — análisis y fases Flutter
- [`docs/constitution.md`](docs/constitution.md) — principios
- [`docs/plan-fases.md`](docs/plan-fases.md) — fases infra RN (histórico)
- [`docs/melodix-web-analisis.md`](docs/melodix-web-analisis.md) — referencia UX Melodix-Web
- [`docs/qa-checklist.md`](docs/qa-checklist.md) — QA + defensa

---

## Licencia / uso académico

Proyecto personal académico (**TFG**). El código se publica como referencia de prototipo; respeta los términos de las APIs y servicios de terceros (YouTube, Supabase, Deezer) que uses en local.
