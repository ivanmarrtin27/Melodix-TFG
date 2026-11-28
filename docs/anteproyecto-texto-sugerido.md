# Texto sugerido para documentación / presentación

Párrafos listos para adaptar al tono académico. Fuente de verdad de decisiones: [`anteproyecto-cambios.md`](anteproyecto-cambios.md) y [`migracion-flutter.md`](migracion-flutter.md).

---

## Resumen / abstract (fragmento stack)

Melodix es un prototipo académico de aplicación móvil freemium de escucha musical. El cliente se desarrolla con **Flutter** (Dart), priorizando **Android** y dejando iOS para una fase posterior. La autenticación, los perfiles, las playlists, los favoritos y el control de acceso freemium se implementan con **Supabase**. La búsqueda de contenido utiliza la **YouTube Data API v3** exclusivamente en servidor (Edge Function); la reproducción emplea el **IFrame Player oficial de YouTube**. Las portadas y metadatos de catálogo urbano se obtienen de **Deezer** (sin reproducción de audio completo de ese servicio).

---

## Objetivos / alcance MVP

El MVP demuestra: registro e inicio de sesión (o modo invitado), desbloqueo tras un **anuncio simulado** con ventana de **24 horas**, pantalla de inicio con catálogo urbano, búsqueda, reproducción con cola y mini-reproductor, favoritos y playlists. Quedan fuera del MVP la monetización real (AdMob/IAP), el scraping o extractores no oficiales, y la publicación masiva en tiendas como producto cerrado.

---

## Stack tecnológico (viñeta diapositiva)

- Cliente: Flutter 3.x (Android primero; iOS después)  
- Estado / navegación: Riverpod (o Bloc) + go_router  
- Backend: Supabase (Auth, PostgreSQL, RLS, Edge Functions)  
- Búsqueda: YouTube Data API v3 (servidor)  
- Reproducción: YouTube IFrame Player oficial  
- Metadatos / covers: Deezer  
- Freemium: vídeo de anuncio simulado + acceso 24 h  

---

## Arquitectura (guion oral, 30–40 s)

«La app Flutter habla con Supabase para cuenta, biblioteca y el timestamp del anuncio. Cuando el usuario busca o resuelve un tema, la petición pasa por una Edge Function que usa la clave de YouTube solo en el servidor. La reproducción carga el `videoId` en el player embebido oficial, siempre visible. Deezer aporta portadas y charts para el Home urbano, no el audio principal.»

---

## Freemium / anuncios

El acceso completo se condiciona a visionar un **vídeo de anuncio simulado** (del orden de 20 segundos). Tras completarlo, el servidor (o el almacenamiento local en modo invitado) registra el momento y concede **24 horas** de uso. En el MVP no se integra AdMob; la lógica del gate demuestra el modelo freemium de forma defendible académicamente.

---

## Plataformas

El desarrollo y la demostración priorizan **Android** (emulador, dispositivo y, en su caso, APK de preview / Play Console de prueba). **iOS** se contempla como trabajo posterior una vez estable el núcleo en Android.

---

## Limitaciones (conclusiones / riesgos)

Melodix no sustituye a YouTube Music ni oculta el reproductor: el embed debe permanecer visible conforme a las políticas de YouTube. Las cuotas de la Data API limitan el volumen de búsquedas. No se emplean técnicas de scraping ni descarga no autorizada de audio. La publicación en Google Play, si se realiza, deberá respetar las políticas de la tienda y de los servicios de terceros utilizados.

---

## Trabajo futuro (una diapositiva)

- Integración de anuncios reales (AdMob) e IAP  
- Paridad iOS  
- Capas UI restantes (búsqueda rica, biblioteca avanzada, player enriquecido)  
- Posible ampliación de metadatos; sin abandonar APIs oficiales  
