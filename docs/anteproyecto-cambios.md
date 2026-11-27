# Cambios a aplicar en la documentación del anteproyecto Melodix

Documento **operativo**: no sustituye el PDF/PPTX originales. Sirve para actualizar memoria, diapositivas y defensa oral cuando cambie la solución técnica.

**Fecha de esta revisión:** 2026-11-27  
**Estado:** decisiones de arquitectura cerradas para MVP (v1).

---

## 1. Resumen del cambio

| De (anteproyecto original) | A (solución actual) |
|----------------------------|---------------------|
| Backend Firebase **o** Supabase (pendiente) | **Supabase** fijo (Auth, Postgres, RLS, Edge Functions) |
| Audio: Expo AV con ficheros propios **y/o** mención genérica de YouTube iframe; metadatos Deezer | **YouTube Data API v3** (búsqueda) + **IFrame Player oficial** (reproducción) + cola/prefetch |
| UX genérica de streaming freemium | **UX propia**: play/next rápido con cola local + prefetch; catálogo amplio vía Data API |
| Anuncios tipo AdMob / por decidir | **Vídeo simulado** (~20 s) + acceso 24 h (`last_ad_watched_at` en servidor) |
| Favoritos / likes poco concretos en MVP | **Favoritos (likes) en v1** junto a playlists |
| Monedas / saltar anuncio / IAP en el resumen | **Fuera del MVP**; solo gate 24 h + anuncio simulado. Monedas/IAP = trabajo futuro |
| Catálogo propio pequeño como camino principal | Catálogo amplio vía YouTube (resultados oficiales de búsqueda) |

**Mensaje corto para defensa:** Melodix es una app freemium de escucha musical con UX rápida (play/next con poca fricción); el contenido se busca y reproduce con APIs oficiales de YouTube; la cuenta, playlists, favoritos y el gate de anuncio viven en Supabase.

---

## 2. Tabla de sustitución (sección → antigua → nueva)

> Si en el futuro cambia otra decisión, **añade filas** a esta misma tabla (no crees otro fichero).

| Sección del anteproyecto | Texto / idea antigua | Texto / idea nueva |
|--------------------------|----------------------|--------------------|
| Objetivo / producto | App de streaming musical freemium (prototipo) | Sin cambio de visión: freemium de escucha; se concreta el **cómo** técnico |
| Experiencia de usuario | UX genérica de streaming | **Decisión propia:** reproducción inmediata, cambio de pista con poca fricción y sensación de catálogo amplio, lograda con cola/prefetch + Data API |
| Arquitectura de audio | Expo AV + pistas propias; Deezer para metadatos; YouTube iframe ambiguo | **Búsqueda:** YouTube Data API v3. **Repro:** IFrame Player API (`react-native-youtube-iframe`). **Cola local** (Zustand) + prefetch del siguiente `videoId` |
| Fuentes de contenido | Ficheros propios / Deezer / YouTube mezclado | Fuente principal de reproducción: **vídeos de YouTube embebidos**. Deezer queda **fuera del MVP** (opcional futuro solo metadatos, si se justifica) |
| Backend | Firebase vs Supabase pendiente | **Supabase**: Auth email/password, perfiles, playlists, favoritos, `last_ad_watched_at`, Edge Function proxy de búsqueda |
| Monetización / freemium | AdMob, anuncios reales, monedas/skip | **Vídeo de anuncio simulado** (local/hosted). Tras verlo → 24 h de acceso. AdMob / monedas / IAP = post-MVP |
| Player UI | Controles propios sobre audio local | Controles Melodix + **player YouTube visible** (política de embed). Mini-player persistente |
| Stack móvil | Expo / React Native | Expo + TypeScript + Expo Router + NativeWind; logo en `assets/branding/melodix-logo.png` |
| Seguridad / claves | No detallado | API key de YouTube **solo en servidor** (Edge Function); nunca en el cliente |
| Riesgos | Genéricos | Declarar: cuotas Data API, player visible, políticas ToS/embed, age-gate/ads de YouTube, latencia de carga del iframe |
| Alcance MVP | Variable | Auth, gate 24 h, búsqueda, player+cola, playlists, favoritos, home/perfil dark+rojo |
| Fuera de alcance | Poco explícito | **Prohibido:** scraping, innertube, yt-dlp, wrapper oculto sobre YouTube Music, eludir DRM |
| Diapositiva “cómo funciona” | Flujo genérico | Diagrama: App → Supabase (auth/datos/gate) → Edge Function → Data API; App → IFrame Player (videoId) |
| Conclusiones / viabilidad | Viable con audio propio | Viable académicamente con **APIs oficiales**; honestidad sobre limitaciones del embed |

---

## 3. Cómo explicar audio y UX (guion corto)

Usar en memoria y/o una diapositiva de “arquitectura / experiencia”:

1. Melodix busca fluidez de escucha: reproducción inmediata y pasar de pista con poca fricción, con sensación de catálogo grande.
2. Melodix **no** implementa un navegador/wrapper sobre YouTube Music ni extracción no oficial de audio.
3. Melodix usa el **player embebido oficial de YouTube** y la **Data API v3** para búsqueda, cumpliendo políticas de Google/YouTube en la medida del prototipo académico.
4. La “rapidez” de play/next se logra con **cola en memoria + prefetch del siguiente `videoId`**, no con streams crudos.

---

## 4. Stack a declarar (checklist de frases)

- [x] Frontend: Expo (React Native), TypeScript, Expo Router, NativeWind.
- [x] Backend: Supabase (Auth, PostgreSQL, RLS, Edge Functions).
- [x] Catálogo/búsqueda: YouTube Data API v3 (vía Edge Function `youtube-search`; key en secret).
- [x] Reproducción: YouTube IFrame Player (oficial).
- [x] Estado de cola: cliente (p. ej. Zustand).
- [x] Freemium: vídeo anuncio **simulado** + ventana de 24 h.
- [x] Persistencia usuario: playlists + favoritos en Supabase.
- [x] Branding: identidad Melodix (logo, dark + acento rojo según capturas).

> MVP código/docs **cerrado (F0–F8)**. Pendiente humano: setear `YOUTUBE_API_KEY` para búsqueda E2E; opcional EAS preview. Checklist oral: `docs/qa-checklist.md` §9 / §6 de este fichero.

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

---

## 6. Checklist de párrafos / diapositivas a revisar

Marcar al editar PDF/PPTX o al preparar la defensa:

- [ ] Resumen / abstract (tecnologías citadas)
- [ ] Objetivos específicos (alcance MVP)
- [ ] Estado del arte / referencias (contexto de mercado genérico OK; no “inspirado en” un clone concreto; centrar stack en YouTube oficial + Supabase)
- [ ] Arquitectura / diagrama de componentes
- [ ] Stack tecnológico (tabla o bullets)
- [ ] Modelo de datos (users/profiles, playlists, likes, `last_ad_watched_at`)
- [ ] Flujo freemium / anuncios
- [ ] Reproducción y búsqueda (Data API + IFrame)
- [ ] Seguridad (RLS, claves, sin key en cliente)
- [ ] Planificación / fases (alineado con `docs/plan-fases.md`)
- [ ] Riesgos y limitaciones
- [ ] Conclusiones y trabajo futuro (AdMob, iOS, metadatos Deezer opcionales…)
- [ ] Bibliografía / enlaces (docs YouTube Data API, IFrame API, Supabase)

---

## 7. Cómo usar este fichero

1. Antes de tocar el PDF/PPTX, leer la tabla de la §2.
2. Sustituir cada idea antigua por la nueva (copia/pega adaptado al tono académico).
3. Actualizar diagramas y capturas si contradicen el stack.
4. Si surge una **nueva decisión** (p. ej. añadir Deezer metadatos), añadir una fila aquí **y** una entrada en `MEMORY.md`.

**No reescribir automáticamente los binarios originales desde el agente:** este MD es la fuente de verdad de los cambios.
