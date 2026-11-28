# MEMORY.md — Melodix

Estado vivo del proyecto. Actualizar al **cerrar cada fase** o al tomar una decisión.

## Estado actual

- **Decisión (2026-11-28): migrar cliente a Flutter.** Android **primero** (demo / APK / Play); **iOS después**. Docs de migración en `docs/migracion-flutter.md`.
- **Modo activo: F0 docs migración Flutter DONE** — análisis, anteproyecto-cambios, texto sugerido, README con placeholders Drive (lector). Código **Expo/RN no borrado** (referencia hasta el port).
- **Próximo (cuando confirme el usuario):** **F1 scaffold Flutter** (app mínima tema Melodix + tabs stub).
- **Prototipo RN:** F0–F8 infra DONE · UI-2 Home DONE (urbano + mini-player). Queda como referencia de lógica/UX; sin features nuevas salvo bugs críticos.
- **Infra conservada (compartida con Flutter):** Supabase Auth/guest, ad-gate RPC, EF `youtube-search`, schema library, secret YouTube en servidor.
- **Supabase:** `melodix` (`dcbpqkabfkcodwakgykl`).
- **EAS / smoke QA RN:** deprioritizados frente al port Flutter (salvo demo puntual del prototipo).

## Decisiones (con porqué)

| Decisión | Porqué |
|----------|--------|
| **Flutter + Android-first (2026-11-28)** | Usuario decide migrar; Android como entrega TFG principal; iOS después; RN/Expo = referencia |
| **No borrar RN aún** | Port por fases; lógica pura y Home sirven de mapa 1:1 |
| **Drive lector en README** | Enlaces doc/presentación preferidos en Drive; placeholders hasta URLs reales |
| **Home catálogo urbano fresco (2026-11-28)** | Seeds amplios + queries 2025/26 + chart género 122 + albums por release_date |
| **Home seeds urbano ES/LATAM (2026-11-27)** | Usuario rechazó catálogo genérico (supersedido por catálogo fresco) |
| **UI-2 Home + urbano default (2026-11-27)** | Home funcional + predeterminado urbano (Deezer) |
| **Resolve estricto título+artista** | Prohibido fallback a demos ajenas |
| **UI wipe EMPTY + reset por capas** | Histórico RN; no bloquear Flutter |
| **Conservar toggle cover\|video + IFrame ≥200×200** | UX música-first + ToS YouTube; reimplementar en Flutter |
| **No portar yt-dlp / streamFallback del web** | Viola ToS |
| **Supabase** (no Firebase) | Auth + SQL + RLS + Edge Functions |
| **Anuncio simulado 24 h** (no AdMob en MVP) | Demuestra freemium |
| **YouTube Data API + IFrame oficial** | Catálogo amplio defendible |
| **Key YouTube en Edge Function** | Evita filtrar cuota/credenciales en el cliente |
| **Deezer solo covers/metadata** | Portadas/charts; no audio full |
| **Un solo host IFrame** | Mini = chrome; embed legal en host raíz |
| **Zustand / Expo / NativeWind** | Histórico RN; en Flutter → Riverpod/Bloc + ThemeData |

## Errores a evitar

- No citar Meulify en docs de anteproyecto
- Wrappers no oficiales / scraping / yt-dlp
- API key YouTube en el bundle cliente (Expo **o** Flutter)
- Gate 24 h solo local para cuentas reales
- Reescribir PDF/PPTX sin `docs/anteproyecto-cambios.md`
- Borrar el árbol RN antes de paridad Flutter en auth/gate/home/player
- Scaffold Flutter masivo sin confirmación (F1 solo cuando diga el usuario)
- Abrir varias fases de migración a la vez
- Ocultar IFrame / audio-only ilegal
- Commitear secretos / `service_role`
- Olvidar políticas Play Store al hablar de publicación Android

## Próximos pasos

1. **Usuario:** pegar URLs reales de Drive (doc + presentación, modo lector) en `README.md`.
2. **Usuario:** confirmar **F1 scaffold Flutter**.
3. Tras F1: F2 Auth → F3 Ad-gate → F4 Home → F5 Player (ver `docs/migracion-flutter.md`).
4. Actualizar PDF/PPTX con la tabla de `docs/anteproyecto-cambios.md`.

## Historial breve

- **2026-11-28:** **Decisión Flutter** — docs migración + anteproyecto-cambios + texto sugerido + README Drive placeholders + MEMORY; RN intacto.
- **2026-11-28:** Acceso rápido → tiles horizontales tipo Spotify con covers; Novedades por release + catálogo urbano fresco (prototipo RN).
- **2026-11-27:** **UI-2 Home DONE** (RN) — urbano, resolve YT, mini-player.
- **2026-11-27:** UI-1 shell / wipe EMPTY / F0–F8 infra — histórico RN; infra Supabase reutilizable en Flutter.
