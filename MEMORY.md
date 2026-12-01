# MEMORY.md — Melodix

Estado vivo del proyecto. Actualizar al **cerrar cada fase** o al tomar una decisión.

## Cómo arrancar en este PC

Siempre en PowerShell (Flutter en `C:\Users\FA506\develop\flutter`):

```powershell
cd "c:\Users\FA506\OneDrive\Desktop\Proyectos propios\Proyecto Musica\Melodix-App-v0.1\melodix_flutter"
$env:Path = "C:\Users\FA506\develop\flutter\bin;" + $env:Path
$env:TEMP = "C:\Temp\flutter-build"; $env:TMP = $env:TEMP
flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0
```

- Abrir Opera en **http://127.0.0.1:8080** (nunca `0.0.0.0` en la barra).
- Guest funciona.
- Atajo: `melodix_flutter/run_web.ps1`.

## Estado actual

- **Branch activa de reingeniería:** `feat/meulify-inspired-rearch` (2026-11-30).
- **Reset limpio (2026-11-28):** cliente **Flutter-only**. Expo / React Native **eliminado** del repo (sin referencia RN).
- **F1 scaffold + API música: DONE** en `melodix_flutter/` — tema dark + `#e11d2e`, deps Riverpod/go_router/supabase, `lib/features/music/**` (Deezer, youtube-search, resolve + tests).
- **F2 Auth + guest + shell: DONE** — pantalla auth full-bleed (Google + Apple solo iOS + guest), `AuthStatus` loading|authenticated|guest|signedOut, guest en SharedPreferences, redirects go_router, MainShell 4 tabs, perfil con logout.
- **Auth polish (2026-11-28): DONE** — hero logo/wordmark, atmósfera dark + wash `#E11D2E`, CTAs homogéneos con loading/press, entrance + ambient (respeta reduced motion).
- **F4 Home urbano UI: DONE (2026-11-28)** — `HomeScreen` con saludo ES, hero álbum, rails (Para ti / Novedades / Artistas / Más escuchado), Top urbano; `homeCatalogProvider` (Deezer); tap → player.
- **FASE 0 reingeniería Meulify-inspired (2026-11-30): DONE** — docs `AUDIT`, `MIGRATION_PLAN`, `FEATURE_PARITY`, `ARCHITECTURE`, `REFERENCES`, `IMPLEMENTATION_STATUS`.
- **FASE 1–2 foundation (2026-11-30): DONE** — `lib/core/` (errors, media interfaces + Deezer/YT/local adapters, `PlaybackController` state machine), deps `just_audio` / `audio_session` / `audio_service` (Path B only).
- **F5 Player IFrame (2026-11-30): DONE** — paquete `youtube_player` ^4.0.3 (sucesor de `youtube_player_iframe`); `features/player/` (cola pura + prefetch, bridge IFrame, mini + full sheet); Home tap → `resolve_playback` → `videoId` → IFrame visible ≥200×200; sesión en shell (tabs no matan playback). Path B local sigue stub.
- **Full player UI polish (2026-11-30): DONE** — sheet estilo Apple Music / Melodix-Web: fondo blur portada, grabber, portada redondeada con sombra, título+artista + círculos heart/⋯, scrubber con REPRODUCIENDO, transport blanco, fila letras(stub)/cola/shuffle. Quitados chevron cerrar, SegmentedButton Portada|Vídeo y embed extra bajo la portada. Cover↔vídeo = mismo slot cuadrado (≥200); tap portada o badge → IFrame. **Fullscreen edge-to-edge** (100% viewport, `useSafeArea: false`, sin radio superior / half-sheet).
- **F6 Search (2026-11-30): DONE** — `SearchScreen` + `SearchController` (debounce 450 ms, cancel stale); EF `youtube-search`; tap → `playTracks`; historial local SharedPreferences; enrich Deezer opcional si falta thumb.
- **F7 Library (2026-11-30): DONE** — favoritos + playlists; auth→Supabase RLS; guest→`LocalLibraryStore` (SharedPreferences, merge-ready); UI Biblioteca/Me gusta/detalle; like + add-to-playlist en Buscar/player. Perfil stub. Ad-gate sigue diferido a F8.
- **Infra conservada:** Supabase Auth/profiles/RLS, ad-gate RPC (sin UI aún; **diferido a F8 al final**), EF `youtube-search`, schema library, secret YouTube en servidor.
- **Supabase:** `melodix` (`dcbpqkabfkcodwakgykl`).
- **Próximo:** **F8 Ad-gate** (al final).

## Decisiones (con porqué)

| Decisión | Porqué |
|----------|--------|
| **Flutter-only limpio (2026-11-28)** | Usuario pide empezar “desde 0”; borrar RN/Expo y clutter; un solo cliente |
| **Android-first** | Entrega TFG principal; iOS después |
| **F2: Google + Guest; Apple solo iOS** | Opción B; Android sin botón Apple |
| **F2: sin email/password** | UX social/guest; spec antigua 002 era email (histórico RN) |
| **F2: tabs stub vacíos; music/** intacto** | Auth/shell primero; Home/Search UI en F4/F6 |
| **F4: tap actualiza mini-player stub; sin IFrame** | Player real = F5; Home solo catálogo + selección |
| **F5: `youtube_player` (no iframe legacy)** | pub.dev: `youtube_player_iframe` deprecado; sucesor oficial IFrame API; Flutter 3.50+/Dart 3.14 OK |
| **F5: un solo IFrame (mini XOR full)** | ToS visible; evitar dos WebViews; prefetch = next videoId en memoria |
| **Ad-gate 24 h → F8 al final (2026-11-28)** | Usuario: no hacerlo ahora; requisito conservado; tras UI/player/biblioteca, antes de QA |
| **API música migrada antes del wipe RN** | No perder búsqueda / Deezer / resolve |
| **Resolve estricto título+artista** | Prohibido fallback a demos ajenas |
| **Conservar toggle cover\|video + IFrame ≥200×200** | UX música-first + ToS YouTube (F5) |
| **Full player: swap cover↔vídeo en mismo slot** | Screenshot Apple-like; sin segundo embed; IFrame visible ≥200 en modo vídeo |
| **Supabase** (no Firebase) | Auth + SQL + RLS + Edge Functions |
| **Anuncio simulado 24 h** (no AdMob en MVP) | Demuestra freemium (implementar al **final**, F8) |
| **YouTube Data API + IFrame oficial** | Catálogo amplio defendible |
| **Key YouTube en Edge Function** | Evita filtrar cuota/credenciales en el cliente |
| **Deezer solo covers/metadata** | Portadas/charts; no audio full |
| **Riverpod + go_router** | Estado y navegación Flutter |
| **Reingeniería Meulify-inspired (2026-11-30)** | UX/arquitectura inspirada; **no** navegador multi-web ni scraping; Path A IFrame vs Path B just_audio local |
| **Tabs: mantener Buscar** (2026-11-30) | Estabilidad F6; “Explorar” aplazado |
| **just_audio solo Path B** | Local/streams autorizados; nunca rip YouTube |
| **F7: guest library local (SharedPreferences)** | RLS solo authenticated; guest offline merge-ready; cloud al login |

## OAuth Google — estado

- **App:** cableada (`google_sign_in` 7.x → `signInWithIdToken`).
- **Infra (2026-11-28):** consent Melodix + clientes Web/Android en GCP `fabled-buckeye-516011-g2`; SHA-1 debug `8E:90:C0:16:…:E1:86`; package `com.melodix.app.melodix`; `GOOGLE_WEB_CLIENT_ID` en `.env` local; Supabase Google **ENABLED**.
- **Smoke:** reiniciar app y «Continuar con Google» con un test user (consent en Prueba). Guía: `docs/oauth-google-setup.md`.

## Errores a evitar

- Wrappers no oficiales / scraping / yt-dlp
- API key YouTube en el bundle cliente
- Gate 24 h solo local para cuentas reales
- Reescribir PDF/PPTX sin `docs/anteproyecto-cambios.md`
- Abrir varias fases a la vez
- Ocultar IFrame / audio-only ilegal
- Commitear secretos / `service_role`
- Olvidar políticas Play Store al hablar de publicación Android
- Implementar ad-gate “de paso” antes de F8 (está diferido al final)
- Copiar código/assets/brands de Meulify / Namida / Harmonoid

## Próximos pasos

1. **F8 Ad-gate 24 h** (al final) — anuncio simulado + RPC `mark_ad_watched` + bloqueo (cuentas reales server-side).
2. Smoke: Biblioteca favoritos/playlists; Buscar → like; Home → resolve; Google Sign-In.
3. F9 QA / defensa / APK preview.
4. (Opcional) merge guest→cloud al login; Path B scanner local.
5. (Opcional) URLs Drive lector en `README.md`; actualizar PDF/PPTX con `docs/anteproyecto-cambios.md`.

## Skills del proyecto (`.agents/skills/`)

| Skill | Por qué |
|-------|---------|
| `flutter-skill` | Ya existía — inspección/automatización Flutter MCP |
| `e2e-testing` | Ya existía — e2e multiplataforma vía MCP |
| `supabase` | **Instalada 2026-11-30** — oficial (`supabase/agent-skills`); Auth/EF/RLS |
| `supabase-postgres-best-practices` | **Instalada 2026-11-30** — schema/RLS/Postgres |

**Omitidas:** RN/Expo (`vercel-react-native-skills`, Software Mansion), skills Flutter marketplace con <100 installs / ruido UI genérico, Meulify/scrape, LobeHub/paid.

## Historial breve

- **2026-11-30:** Full player edge-to-edge (sheet 100% viewport). Fix resolve: cliente usaba JWT anon legacy; plataforma exige publishable → `.env` con `SUPABASE_PUBLISHABLE_KEY`; EF `youtube-search` v4 acepta JWT legacy + publishable. YouTube API en secret sigue dando 400 badRequest → hace falta `YOUTUBE_API_KEY` válida (`supabase secrets set`). Skills: supabase + postgres best practices.
- **2026-11-30:** Arranque web documentado (MEMORY + README + `run_web.ps1`). Player web: autoplay bloqueado tras resolve → hint + controles YT; Home: Para ti = releases (álbum/single/EP), Novedades enriquecidas, Top urbano colapsable (5).
- **2026-11-30:** **F7 Library** favoritos/playlists (Supabase RLS + guest local). Próximo = **F8 Ad-gate**.
- **2026-11-30:** **F6 Search** UI + EF + historial + `playTracks`.
- **2026-11-30:** **F5 Player** IFrame (`youtube_player`) + cola/prefetch + mini/full; Home → resolve → videoId.
- **2026-11-30:** FASE 0 audit docs + FASE 1–2 foundation (`PlaybackController`, media providers, deps Path B). Branch `feat/meulify-inspired-rearch`.
- **2026-11-28:** **F4 Home** urbano (Deezer rails/hero/top; mini-player stub al tap). Próximo = **F5 Player**.
- **2026-11-28:** Auth polish (hero/atmósfera/CTAs/motion).
- **2026-11-28:** Decisión usuario: ad-gate **no ahora** → diferido a **F8 al final**; próximo = **F4 Home**.
- **2026-11-28:** F2 Auth + guest + shell Flutter (Google/Apple iOS/guest; stubs; ad-gate no en F2).
- **2026-11-28:** Reset Flutter-only — RN/Expo borrado; API música en `lib/features/music/`; docs reescritas.
- **2026-11-28:** F1 scaffold `melodix_flutter/` + Flutter SDK instalado.
- **2026-11-28:** Decisión migrar a Flutter (histórico: hubo prototipo Expo).
- **2026-11-27:** UI-2 Home / infra Supabase (histórico RN; lógica portada donde aplica).
