# REFERENCES — investigación Meulify / Flutter music (2026-11-30)

Registro honesto de accesibilidad. Si una fuente no se pudo leer bien, se marca **INACCESIBLE / LIMITADO**.

---

## 1. Meulify (producto)

| URL | Estado | Qué se obtuvo |
|-----|--------|---------------|
| https://meulify.top/ | **OK** | Landing: playlists, letras, IA DJ, multi-fuente como “navegador”, mods, podcasts; disclaimer: canciones desde web original |
| https://meulify.top/faqs | **OK** | Es un navegador+player; no aloja ni descarga webs; archivos locales del usuario sí; gratis con anuncios/GOATs; salas; mods |
| https://meulify.top/en/roadmap | **OK** | Historia 2025–2026; Meulify 2.0 rebuilt nativo + browser inside (testing); roadmap PC/Mac, CarPlay, playlists colaborativas |
| https://t.me/s/meulify | **OK** (vista pública) | Alphas 2.0.0: APK ~28–29 MB (antes ~130+ MB); browser de fuentes; fixes player/notif/karaoke/EQ/MAI DJ; iOS TestFlight retrasado |

**Nota:** no se descargaron ni desensamblaron APKs. No se copió branding/código.

---

## 2. GitHub / open source (referencia conceptual)

| Proyecto | URL | Estado | Uso para Melodix |
|----------|-----|--------|------------------|
| Namida | https://github.com/namidaco/namida | **LIMITADO** — página repo accesible; README corto (“Music & Video Player with Youtube Support”); **no** se clonó ni se copió código/assets | Solo ideas de arquitectura local+YT; **prohibido** copiar extractor no oficial |
| Harmonoid | https://github.com/harmonoid/harmonoid | **LIMITADO** — repo accesible; descripción music player desktop/mobile; sin deep-dive de código | UX biblioteca local |
| Flutter-Music-Player (iampawan) | https://github.com/iampawan/Flutter-Music-Player | **LIMITADO** — repo accesible; tutorial histórico | Patrones UI antiguos; no stack Melodix |
| just_audio | https://pub.dev/packages/just_audio | **OK** — v0.10.6 (stable) | Path B local/authorized streams |
| audio_service | https://pub.dev/packages/audio_service | **OK** — v0.18.19 | Notificaciones / background path B |
| audio_session | https://pub.dev/packages/audio_session | **OK** — v0.2.4 | Focus / sesión audio |

---

## 3. Docs Melodix internos (ya en repo)

| Doc | Rol |
|-----|-----|
| `AGENTS.md` / `docs/constitution.md` | Límites legales y stack |
| `docs/plan-fases.md` | Fases TFG (F5 player siguiente; F8 ad-gate al final) |
| `MEMORY.md` | Estado vivo |
| `docs/oauth-google-setup.md` | OAuth Google |
| `docs/migracion-flutter.md` | Histórico RN→Flutter |

---

## 4. APIs oficiales relevantes

| API | Uso Melodix |
|-----|-------------|
| YouTube Data API v3 | Búsqueda vía EF (servidor) |
| YouTube IFrame Player API | Reproducción oficial (F5) |
| Deezer public API | Covers/charts/metadata |
| Supabase Auth/DB/Functions | Backend |

Docs oficiales no se re-pegaron íntegras aquí; se consultan en developer.google.com / developers.deezer.com / supabase.com según necesidad de implementación.

---

## 5. Qué NO se usó como fuente de código

- Código fuente Meulify (cerrado / APK).
- Código Namida/Harmonoid (no clonado; referencia conceptual only).
- Innertube / yt-dlp / scrapers de YouTube Music.

---

## 6. Conclusión para arquitectura Melodix

Meulify 2.0 valida el atractivo de: app nativa ligera, multi-capa UI, local files, home rica, player pulido.  
Melodix adopta la **UX inspiración** y rechaza el **modelo navegador multi-web no oficial**. El split IFrame vs just_audio queda fijado en `ARCHITECTURE.md`.
