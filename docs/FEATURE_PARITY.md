# FEATURE_PARITY — Meulify 2.0 vs Melodix

Fuentes Meulify: sitio (`meulify.top`, FAQs, roadmap EN), canal Telegram público (`t.me/s/meulify`).  
Melodix: código + docs del repo (2026-11-30).

**Leyenda estado Melodix:**  
`DONE` · `PARTIAL` · `PLANNED` · `DEFERRED` · `OUT` (fuera de alcance TFG / ilegal) · `N/A`

---

## 1. Posicionamiento (delta legal)

| Tema | Meulify (declarado) | Melodix |
|------|---------------------|---------|
| Modelo | “Navegador” que abre webs que el usuario elige; UI propia encima | App freemium con **APIs oficiales** + IFrame YouTube |
| Catálogo | Multi-fuente web (usuario elige) | YouTube (Data API + IFrame) + Deezer metadata |
| Descarga de webs | FAQs: no descarga música de las webs | No descarga / no rip |
| Archivos locales | Sí (MP3/M4A/FLAC del dispositivo) | **PLANNED** path B (`just_audio`) |
| Monetización | Anuncios + moneda GOATs | Anuncio simulado 24 h (**DEFERRED F8**) |

Melodix **no** busca paridad de “abrir cualquier web con scrapers”. La inspiración es UX (home densa, mini-player, biblioteca, polish), no el stack de fuentes arbitrarias.

---

## 2. Matriz de features

| Feature Meulify / 2.0 | Melodix hoy | Target Melodix | Notas |
|-----------------------|-------------|----------------|-------|
| Reproductor nativo fluido | Stub mini-player | IFrame + cola (F5) | Path A oficial |
| Playlists ilimitadas | Schema Supabase; UI stub | F7 | KEEP backend |
| Letras sincronizadas | No | OUT / opcional post-MVP | Sin scraping ilegal |
| Karaoke / control voz | No | OUT MVP | — |
| IA DJ (MAI) | No | OUT MVP | — |
| Salas colaborativas / QR | No | OUT MVP | — |
| MeuliWind / Recap historias | No | OUT MVP | — |
| Mods (título/artista/cover) | No | OUT MVP | — |
| Podcasts multi-fuente | No | OUT MVP | — |
| Radio live multi-fuente | No | OUT MVP | — |
| Crossfade / mixes dual | No | OUT MVP | — |
| Ecualizador DSP | No | OUT MVP | — |
| Import playlist CSV/ZIP | No | PLANNED opcional | Tras F7 |
| Archivos locales | No | PLANNED (stub interface ahora) | just_audio path B |
| Notificación / lock screen | No | PLANNED path B; IFrame limitado | audio_service local |
| Themes (cristal, AMOLED) | Dark only | Theme API stub light/AMOLED | Tokens Melodix |
| Multi-idioma UI | ES | ES (MVP) | Más idiomas post |
| Android store | Dev APK | Android-first TFG | — |
| iOS | — | Gap sin Xcode en Win | Documentado |
| Auth social / guest | Google + guest (+ Apple iOS) | DONE | KEEP |
| Home / discovery rails | DONE (Deezer) | KEEP + pulir | — |
| Búsqueda | EF lista; UI stub | F6 | — |
| Freemium ad gate | RPC sí; UI no | F8 final | DEFERRED |
| GOATs / moneda | — | N/A | No en Melodix |
| Browser multi-web | — | OUT | Constitución |

---

## 3. Paridad UX “deseable” (sin violar límites)

Estas son inspiraciones **seguras** a portar conceptualmente:

1. Home rica con rails y hero (ya F4).
2. Mini-player persistente + full player con cover dominante.
3. Biblioteca clara (favoritos + playlists).
4. Búsqueda rápida con resultados accionables.
5. Feedback de carga/estado de reproducción (state machine).
6. Opción futura de biblioteca local (como Meulify FAQs: solo archivos del usuario).

---

## 4. Deltas que Melodix NO implementará (MVP TFG)

- Navegador embebido multi-origen estilo Meulify 2.0.
- Extracción de audio de YouTube / YouTube Music wrappers.
- Rooms, AI DJ, Recap, karaoke, EQ avanzado, crossfade dual.
- AdMob / pagos reales (anuncio simulado sí, al final).

---

## 5. Prioridad TFG (orden honesto)

1. Player IFrame + cola (bloqueante percepción “app de música”).
2. Search UI.
3. Library UI.
4. Ad-gate 24 h.
5. QA / APK defensa.
6. (Opcional) local files polish.
