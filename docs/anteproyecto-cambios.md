# Cambios a aplicar en la documentación del anteproyecto Melodix

Documento **operativo**: no sustituye el PDF/PPTX originales. Sirve para actualizar memoria, diapositivas y defensa oral cuando cambie la solución técnica.

**Fecha de esta revisión:** 2026-11-28  
**Estado:** decisiones de arquitectura cerradas para MVP (v1); cliente **Flutter-only** (reset limpio; RN eliminado).

---

## 1. Resumen del cambio

| De (anteproyecto original) | A (solución actual) |
|----------------------------|---------------------|
| Backend Firebase **o** Supabase (pendiente) | **Supabase** fijo (Auth, Postgres, RLS, Edge Functions) |
| Stack móvil Expo / React Native | **Flutter 3.x** (cliente único); prototipo Expo/RN **eliminado** del repo (2026-11-28) tras portar la API de música |
| Plataformas genéricas / iOS+Android a la vez | **Android primero** (demo, APK / Play Store de prueba); **iOS después** |
| Audio: Expo AV con ficheros propios **y/o** mención genérica de YouTube iframe; metadatos Deezer | **YouTube Data API v3** (búsqueda) + **IFrame Player oficial** (reproducción) + cola/prefetch |
| UX genérica de streaming freemium | **UX propia**: play/next rápido con cola local + prefetch; Home **urbano** (Deezer covers/charts + resolve YT) |
| Anuncios tipo AdMob / por decidir | **Vídeo simulado** (~20 s) + acceso 24 h (`last_ad_watched_at` en servidor) |
| Favoritos / likes poco concretos en MVP | **Favoritos (likes) en v1** junto a playlists |
| Monedas / saltar anuncio / IAP en el resumen | **Fuera del MVP**; solo gate 24 h + anuncio simulado. Monedas/IAP = trabajo futuro |
| Catálogo propio pequeño como camino principal | Catálogo amplio vía YouTube (resultados oficiales de búsqueda) + Home curado urbano |

**Mensaje corto para defensa:** Melodix es una app freemium de escucha musical con UX rápida (play/next con poca fricción); el cliente se construye en **Flutter (Android-first)**; el contenido se busca y reproduce con APIs oficiales de YouTube; la cuenta, playlists, favoritos y el gate de anuncio viven en Supabase; las portadas del Home urbano vienen de Deezer (sin audio full).

Análisis de migración: [`migracion-flutter.md`](migracion-flutter.md). Texto listo para pegar: [`anteproyecto-texto-sugerido.md`](anteproyecto-texto-sugerido.md).

---

## 2. Tabla de sustitución (sección → antigua → nueva)

> Si en el futuro cambia otra decisión, **añade filas** a esta misma tabla (no crees otro fichero).

| Sección del anteproyecto | Texto / idea antigua | Texto / idea nueva |
|--------------------------|----------------------|--------------------|
| Objetivo / producto | App de streaming musical freemium (prototipo) | Sin cambio de visión: freemium de escucha; se concreta el **cómo** técnico |
| Experiencia de usuario | UX genérica de streaming | **Decisión propia:** reproducción inmediata, cambio de pista con poca fricción, Home urbano y sensación de catálogo amplio (cola/prefetch + Data API + Deezer covers) |
| Arquitectura de audio | Expo AV + pistas propias; Deezer para metadatos; YouTube iframe ambiguo | **Path A (catálogo):** YouTube Data API v3 + **IFrame oficial** + cola/prefetch. **Path B (opcional):** `just_audio` solo para archivos locales / streams autorizados — **nunca** rip de YouTube. Docs reingeniería 2026-11-30: `AUDIT` / `ARCHITECTURE` / `FEATURE_PARITY` |
| Fuentes de contenido | Ficheros propios / Deezer / YouTube mezclado | Reproducción: **vídeos de YouTube embebidos**. **Deezer:** portadas, charts y metadatos del Home urbano (**no** audio full) |
| Backend | Firebase vs Supabase pendiente | **Supabase**: Auth email/password, perfiles, playlists, favoritos, `last_ad_watched_at`, Edge Function proxy de búsqueda |
| Monetización / freemium | AdMob, anuncios reales, monedas/skip | **Vídeo de anuncio simulado** (local/hosted). Tras verlo → 24 h de acceso. AdMob / monedas / IAP = post-MVP |
| Player UI | Controles propios sobre audio local | Controles Melodix + **player YouTube visible** (política de embed). Mini-player persistente; toggle portada/vídeo |
| Stack móvil | Expo / React Native (o “por decidir”) | **Flutter 3.x** + Dart; estado Riverpod (o Bloc); navegación go_router; `supabase_flutter`; embed YouTube oficial |
| Plataformas | iOS y Android en paralelo / sin priorizar | **Android primero**; iOS en fase posterior al núcleo estable |
| Seguridad / claves | No detallado | API key de YouTube **solo en servidor** (Edge Function); nunca en el cliente Flutter |
| Riesgos | Genéricos | Declarar: cuotas Data API, player visible, políticas ToS/embed, age-gate/ads de YouTube, políticas **Play Store**, latencia del embed |
| Alcance MVP | Variable | Auth/guest, gate 24 h, Home urbano, búsqueda, player+cola, playlists, favoritos, branding dark+rojo |
| Fuera de alcance | Poco explícito | **Prohibido:** scraping, innertube, yt-dlp, wrapper oculto sobre YouTube Music, eludir DRM |
| Diapositiva “cómo funciona” | Flujo genérico | Diagrama: App Flutter → Supabase (auth/datos/gate) → Edge Function → Data API; App → IFrame Player (videoId); Deezer → covers/charts |
| Conclusiones / viabilidad | Viable con audio propio / Expo | Viable académicamente con **Flutter + APIs oficiales**; honestidad sobre limitaciones del embed y publicación en tiendas |
| Planificación / fases | Fases Expo F0–F8 | Fases migración Flutter F0–F8 (+ F9 iOS): ver `docs/migracion-flutter.md` |

---

## 3. Cómo explicar audio y UX (guion corto)

Usar en memoria y/o una diapositiva de “arquitectura / experiencia”:

1. Melodix busca fluidez de escucha: reproducción inmediata y pasar de pista con poca fricción, con sensación de catálogo grande y Home urbano.
2. Melodix **no** implementa un navegador/wrapper sobre YouTube Music ni extracción no oficial de audio.
3. Melodix usa el **player embebido oficial de YouTube** y la **Data API v3** para búsqueda, cumpliendo políticas de Google/YouTube en la medida del prototipo académico.
4. La “rapidez” de play/next se logra con **cola en memoria + prefetch del siguiente `videoId`**, no con streams crudos.
5. Deezer aporta **portadas y charts**; no sustituye a YouTube como fuente de reproducción.

---

## 4. Stack a declarar (checklist de frases)

- [ ] Frontend: **Flutter 3.x** (Android-first; iOS después).
- [ ] Estado / rutas: Riverpod (o Bloc) + go_router.
- [ ] Backend: Supabase (Auth, PostgreSQL, RLS, Edge Functions).
- [ ] Catálogo/búsqueda: YouTube Data API v3 (vía Edge Function `youtube-search`; key en secret).
- [ ] Metadata / covers Home: Deezer (sin audio full).
- [ ] Reproducción: YouTube IFrame Player (oficial).
- [ ] Estado de cola: cliente (Riverpod/Bloc + lógica pura).
- [ ] Freemium: vídeo anuncio **simulado** + ventana de 24 h.
- [ ] Persistencia usuario: playlists + favoritos en Supabase.
- [ ] Branding: identidad Melodix (logo, dark + acento `#e11d2e`).
- [ ] Nota honesta: hubo prototipo Expo/RN; el cliente de defensa es **solo Flutter** (RN eliminado del repo).

> Infra y lógica de producto ya validadas en el prototipo RN (F0–F8 + Home). Cliente objetivo = Flutter. Checklist oral: `docs/qa-checklist.md` y §6 de este fichero.

---

## 5. Riesgos y limitaciones a declarar

| Riesgo | Cómo explicarlo |
|--------|-----------------|
| Player YouTube visible | Las políticas de embed exigen un viewport mínimo; no es “solo audio invisible” |
| Cuotas Data API | Búsquedas limitadas por cuota diaria; key en servidor y caché/debounce en UI |
| Políticas embed / ToS | Dependemos de APIs oficiales; cambios de Google pueden afectar al prototipo |
| Anuncios / restricciones de YouTube | El embed puede mostrar ads o restricciones propias de YouTube |
| Anuncio Melodix simulado | En MVP no hay AdMob; el gate 24 h demuestra la lógica freemium |
| No es YouTube Music nativo | No hay API oficial de YT Music para apps de terceros; usamos YouTube estándar |
| Play Store / publicación | Cumplir políticas de Google Play y de terceros; privacy policy si se publica; Android-first reduce alcance inicial |
| Migración Flutter | El prototipo RN documenta la UX; el entregable móvil de defensa apunta a Flutter |

---

## 6. Checklist de párrafos / diapositivas a revisar

Marcar al editar PDF/PPTX o al preparar la defensa:

Verificado en Drive 2026-11-28 (`Documentación Melodix.docx` + `Presentación Melodix.pptx`; binarios idénticos a `docs/anteproyecto/`).

- [x] Resumen / abstract (tecnologías: **Flutter**, no Expo como stack final)
- [x] Objetivos específicos (alcance MVP + **Android primero**)
- [x] Estado del arte / referencias (contexto de mercado genérico OK; centrar stack en Flutter + YouTube oficial + Supabase + Deezer covers)
- [x] Arquitectura / diagrama de componentes (caja “App Flutter”)
- [x] Stack tecnológico (tabla o bullets; quitar Expo/RN como destino)
- [x] Modelo de datos (users/profiles, playlists, likes, `last_ad_watched_at`)
- [x] Flujo freemium / anuncios
- [x] Reproducción y búsqueda (Data API + IFrame) + Home urbano / Deezer
- [x] Seguridad (RLS, claves, sin key en cliente)
- [x] Planificación / fases (alineado con `docs/migracion-flutter.md`)
- [x] Riesgos y limitaciones (incl. Play Store)
- [x] Conclusiones y trabajo futuro (AdMob, **iOS**, player rico…)
- [x] Bibliografía / enlaces (Flutter, YouTube Data API, IFrame API, Supabase, Deezer API)

**Diapositivas concretas a tocar sí o sí**

- [x] Portada / stack (logo Flutter + Supabase + YouTube)
- [x] Diagrama “cómo funciona”
- [x] Tabla comparativa o “tecnologías utilizadas”
- [x] Cronograma / fases (migración Flutter)
- [x] Demo / capturas (cuando existan del cliente Flutter; hasta entonces aclarar prototipo RN de referencia)

---

## 7. Cómo usar este fichero

1. Antes de tocar el PDF/PPTX, leer la tabla de la §2.
2. Sustituir cada idea antigua por la nueva (copia/pega adaptado al tono académico; ver también `anteproyecto-texto-sugerido.md`).
3. Actualizar diagramas y capturas si contradicen el stack.
4. Preferir enlaces Drive en modo **lector** en el README del repo (además de copias locales en `docs/anteproyecto/` si existen).
5. Si surge una **nueva decisión**, añadir una fila aquí **y** una entrada en `MEMORY.md`.

**No reescribir automáticamente los binarios originales desde el agente:** este MD es la fuente de verdad de los cambios.
