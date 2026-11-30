# Melodix (Flutter)

Cliente Android-first de Melodix. Docs de producto en la raíz del repo (`README.md`, `AGENTS.md`, `docs/`).

```bash
cp .env.example .env
flutter pub get
flutter run
flutter analyze
flutter test
```

## Layout

```
lib/
  core/           # env, supabase bootstrap
  theme/          # tokens Melodix
  router/         # go_router
  features/
    music/        # YouTube EF, Deezer, resolve, home catalog
    home|search|library|profile|auth|shell/
```

API música: `lib/features/music/`. Nunca pongas `YOUTUBE_API_KEY` aquí.
