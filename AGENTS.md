# AGENTS.md — Melodix

Contrato corto para humanos y agentes. Detalle: `docs/constitution.md`, `docs/migracion-flutter.md`, `docs/plan-fases.md`.

## Rol

Tú diriges; la IA ejecuta. Una fase a la vez. Sin vibe coding ni features fuera de plan.

**Estado:** migración a **Flutter** (Android-first; iOS después). **F0 docs DONE** — ver `docs/migracion-flutter.md` y `MEMORY.md`. Código **Expo/RN = referencia** (no borrar). **Próximo = F1 scaffold Flutter** solo cuando lo confirme el usuario. No scaffold masivo ni features RN nuevas salvo bugs críticos.

## Stack producto (destino)

- **Flutter 3.x** (cliente) · Riverpod/Bloc · go_router · `supabase_flutter` · IFrame YouTube oficial
- Supabase: Auth, Postgres, RLS, Edge Functions (compartido; sin cambio de backend)
- YouTube Data API v3 (búsqueda, solo servidor) + Deezer covers/charts (sin audio full)
- Anuncio simulado + gate 24 h · Favoritos/playlists · Logo `assets/branding/melodix-logo.png`

## Stack referencia (RN en este repo)

- Expo SDK 58 + TypeScript + Expo Router + NativeWind 4.2.7 + Zustand
- Misma infra Supabase / EF / políticas IFrame; útil como mapa de port hasta F5–F7 Flutter

## Idiomas

- Docs y UI: **español**
- Código (nombres, rutas técnicas): **inglés**

## Comandos

```bash
# Arrancar (Expo Go / emulador / web)
npx expo start

# Plataforma concreta
npx expo start --android
npx expo start --ios
npx expo start --web

# Typecheck
npm run typecheck
# equiv: npx tsc --noEmit

# Unit tests (lógica pura gate + cola)
npm test

# EAS Android preview (requiere cuenta Expo)
# npm install -g eas-cli
# eas login
# eas build:configure   # primera vez → projectId en app.json
# eas build -p android --profile preview

# Supabase (opcional CLI; migraciones en supabase/migrations/)
# supabase login
# supabase link --project-ref dcbpqkabfkcodwakgykl
# supabase db push
# Migraciones: profiles, ad_gate_rpc, playlists_favorites

# Edge Function búsqueda YouTube (key SOLO en secretos servidor)
# supabase functions deploy youtube-search
# supabase secrets set YOUTUBE_API_KEY=tu_clave   # NUNCA en .env de Expo

# Env app: copiar .env.example → .env con URL + anon/publishable key
# Nunca commitear .env, service_role ni YOUTUBE_API_KEY

# Biblioteca (F6): favoritos + playlists vía cliente anon+JWT; sin service_role
# QA / defensa: docs/qa-checklist.md · README.md
```

## Skills (obligatorio antes de implementar)

Antes de implementar UI / React Native / audio / listas / animaciones, leer las skills en `.agents/skills/` (`react-native-best-practices`, `vercel-react-native-skills`, y references `audio` / `animations` / `gestures` según la fase; `radon-mcp` para debug). Detalle por fase: `docs/plan-fases.md`.

## Convenciones

- Specs EARS en `docs/specs/NNN-nombre/`
- Actualizar `MEMORY.md` al cerrar fase o decisión
- Cambios de anteproyecto → tabla en `docs/anteproyecto-cambios.md`
- Skills RN: `.agents/skills/` (usar al implementar)
- Lógica pura separada de UI (cola, gate, mapeo API)
- Tokens UI: `constants/theme.ts` + `tailwind.config.js` (no hardcode de marca en pantallas)

## Límites

**✅** Data API + IFrame oficiales, Supabase, anuncio simulado, favoritos/playlists.

**⚠** Cuotas API, player visible, claves solo en servidor, deps nuevas con aprobación.

**🚫** Scraping / innertube / yt-dlp / wrapper YouTube Music; key en cliente; AdMob en MVP; scaffold fuera de fase; secretos en git; reescribir PDF/PPTX (solo el MD de cambios).

## Verificación

Antes de cerrar tarea: DoD de la fase activa, sin 🚫, MEMORY al día, app o docs coherentes.
