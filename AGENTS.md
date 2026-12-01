# AGENTS.md — Melodix

Contrato corto para humanos y agentes. Detalle: `docs/constitution.md`, `docs/plan-fases.md`.

## Rol

Tú diriges; la IA ejecuta. Una fase a la vez. Sin vibe coding ni features fuera de plan.

**Estado:** cliente **Flutter-only** (Android-first; iOS después). Reset limpio 2026-11-28: Expo/RN eliminado. **F1 + F2 Auth + F4 Home + F5 Player + F6 Search + F7 Library DONE** en `melodix_flutter/`. **Próximo = F8 Ad-gate (al final)**.

## Stack producto

- **Flutter 3.x** (cliente) · Riverpod · go_router · `supabase_flutter` · IFrame YouTube oficial
- Supabase: Auth, Postgres, RLS, Edge Functions (compartido)
- YouTube Data API v3 (búsqueda, solo servidor) + Deezer covers/charts (sin audio full)
- Anuncio simulado + gate 24 h · Favoritos/playlists · Logo `melodix_flutter/assets/branding/melodix-logo.png` (copia en `assets/branding/`)

## Idiomas

- Docs y UI: **español**
- Código (nombres, rutas técnicas): **inglés**

## Comandos

```bash
cd melodix_flutter
cp .env.example .env   # URL + publishable/anon; NUNCA service_role ni YOUTUBE_API_KEY
flutter pub get
flutter run            # Android / -d chrome
flutter analyze
flutter test

# Supabase (opcional CLI; migraciones en supabase/migrations/)
# supabase login
# supabase link --project-ref dcbpqkabfkcodwakgykl
# supabase db push
# supabase functions deploy youtube-search
# supabase secrets set YOUTUBE_API_KEY=tu_clave   # NUNCA en .env del cliente
```

## Skills

En `.agents/skills/` (proyecto):

- `flutter-skill` + `e2e-testing` — UI Flutter / automatización MCP
- `supabase` + `supabase-postgres-best-practices` — Auth, EF, RLS, Postgres (oficial)

Antes de UI Flutter / audio / listas: leer `flutter-skill` (y e2e si aplica). Antes de tocar Supabase/DB: leer `supabase` (+ postgres best practices si schema/RLS).

## Convenciones

- Specs EARS en `docs/specs/NNN-nombre/`
- Actualizar `MEMORY.md` al cerrar fase o decisión
- Cambios de anteproyecto → tabla en `docs/anteproyecto-cambios.md`
- Lógica pura separada de UI (cola, gate, mapeo API) bajo `melodix_flutter/lib/features/…`
- Tokens UI: `lib/theme/` (no hardcode de marca en pantallas)

## Límites

**✅** Data API + IFrame oficiales, Supabase, anuncio simulado, favoritos/playlists, Deezer covers/charts.

**⚠** Cuotas API, player visible, claves solo en servidor, deps nuevas con aprobación.

**🚫** Scraping / innertube / yt-dlp / wrapper YouTube Music; key en cliente; AdMob en MVP; scaffold fuera de fase; secretos en git; reescribir PDF/PPTX (solo el MD de cambios).

## Verificación

Antes de cerrar tarea: DoD de la fase activa, sin 🚫, MEMORY al día, app o docs coherentes.
