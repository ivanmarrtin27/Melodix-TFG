<p align="center">
  <img src="assets/branding/melodix-logo.png" alt="Melodix" width="120" height="120" />
</p>

# Melodix

**App móvil freemium de escucha musical** (prototipo académico / **TFG**). Busca en un catálogo amplio, reproduce con controles rápidos, gestiona playlists y favoritos, y desbloquea el uso tras un anuncio simulado válido **24 horas**.

La reproducción usa el **IFrame Player oficial de YouTube** (sin scraping ni extractores). La búsqueda usa **YouTube Data API v3** solo en servidor (Edge Function). Auth, perfiles, gate y biblioteca viven en **Supabase**. El Home urbano usa **Deezer** para portadas y charts (sin audio full).

> **Estado:** cliente **Flutter-only** (Android-first) · F1–F7 DONE en `melodix_flutter/` · próximo F8 Ad-gate  
> **Marca:** dark + acento `#e11d2e` · logo en `assets/branding/melodix-logo.png`

---

## Documentación

[Documentación Melodix (Google Docs)](https://docs.google.com/document/d/1YZYVVVsJlaqFWDHtDtkKmIIDKnTmtmd-/edit?usp=sharing&ouid=115504478226212248533&rtpof=true&sd=true)

> La carpeta `docs/` del repo son notas técnicas internas de desarrollo (no la documentación oficial del proyecto).

---

## Stack

| Capa | Tecnología |
|------|------------|
| App | **Flutter 3.x** · Android-first · iOS después |
| Backend | Supabase (Auth, Postgres, RLS, Edge Functions) |
| Búsqueda | YouTube Data API v3 → Edge Function `youtube-search` |
| Metadata / covers | Deezer (portadas y charts; no audio full) |
| Repro | IFrame Player oficial de YouTube |
| Freemium | Anuncio simulado ~20 s + RPC `mark_ad_watched` |
| Branding | Dark + acento `#e11d2e` |

---

## Arranque

```bash
cd melodix_flutter
cp .env.example .env   # URL + publishable/anon; nunca service_role ni YOUTUBE_API_KEY
flutter pub get
flutter run            # Android o -d chrome
flutter analyze
flutter test
```

### Variables de entorno (cliente)

Solo claves **públicas** de Supabase en `melodix_flutter/.env`:

```env
SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
SUPABASE_PUBLISHABLE_KEY=YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY
```

### Supabase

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
├── melodix_flutter/     # Cliente Flutter (único)
│   └── lib/features/music/   # API: YouTube EF, Deezer, resolve, catalog
├── supabase/            # Migraciones + Edge Function youtube-search
├── docs/                # Notas técnicas internas (docs oficiales → Google Docs)
├── assets/branding/     # Logo (también en melodix_flutter/assets/)
├── AGENTS.md / MEMORY.md
└── .agents/skills/      # flutter-skill, e2e-testing, supabase, supabase-postgres-best-practices
```

### Smoke-test API música

1. Configura `melodix_flutter/.env` con URL + anon/publishable.
2. `flutter run` → pestaña **Inicio**: carga catálogo Deezer; tap resuelve a `videoId` vía EF.
3. Pestaña **Buscar**: escribe una query → resultados de `youtube-search` (sin key en cliente).

---

## Limitaciones

- Embed oficial visible (~200×200 mínimo); no “solo audio invisible”.
- Sin scraping, innertube, yt-dlp ni wrappers YouTube Music.
- Cuotas Data API; key solo en secretos de servidor.
- Android-first: Play Store exige políticas de Google y terceros.

## Qué no entra en el MVP

- AdMob / IAP / monedas
- Scraping o extracción no oficial
- Audio full de Deezer
- iOS como target principal

## Licencia / uso académico

Proyecto personal académico (**TFG**). Respeta los términos de YouTube, Supabase y Deezer.
