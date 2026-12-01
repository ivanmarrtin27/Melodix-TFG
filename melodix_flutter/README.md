# Melodix (Flutter)

Cliente Android-first de Melodix.

## Documentación

[Documentación Melodix (Google Docs)](https://docs.google.com/document/d/1YZYVVVsJlaqFWDHtDtkKmIIDKnTmtmd-/edit?usp=sharing&ouid=115504478226212248533&rtpof=true&sd=true)

> Arranque y stack: ver `README.md` en la raíz del repo. La carpeta `docs/` son notas técnicas internas.

```bash
cp .env.example .env
flutter pub get
flutter run
flutter analyze
flutter test
```

## Arranque web en este PC (Windows)

```powershell
cd "c:\Users\FA506\OneDrive\Desktop\Proyectos propios\Proyecto Musica\Melodix-App-v0.1\melodix_flutter"
$env:Path = "C:\Users\FA506\develop\flutter\bin;" + $env:Path
$env:TEMP = "C:\Temp\flutter-build"; $env:TMP = $env:TEMP
flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0
```

Abre Opera en **http://127.0.0.1:8080** (no uses `0.0.0.0` en el navegador). Guest OK.

Atajo: `.\run_web.ps1`

**Web / YouTube:** el navegador puede bloquear autoplay con sonido tras el resolve async; el vídeo debe cargar y basta con tocar ▶ en el mini-player (o en el IFrame).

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
