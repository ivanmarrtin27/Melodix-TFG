# Google OAuth (F2) — setup Melodix

La app Flutter llama a `GoogleSignIn` → `supabase.auth.signInWithIdToken`.
**Guest funciona sin OAuth.**

Proyecto Supabase: `melodix` · ref `dcbpqkabfkcodwakgykl`  
URL: `https://dcbpqkabfkcodwakgykl.supabase.co`  
Package Android: `com.melodix.app.melodix`

GCP project (donde viven los Client IDs): `fabled-buckeye-516011-g2` («My First Project»).

---

## Valores ya obtenidos (debug)

| Campo | Valor |
|-------|--------|
| Package / applicationId | `com.melodix.app.melodix` |
| SHA-1 (keystore debug) | `8E:90:C0:16:BF:D8:3F:4C:7E:13:D8:7A:B4:BE:0C:F5:6B:6D:E1:86` |
| SHA-256 (debug) | `A5:FA:3F:49:6F:8A:A8:A3:95:5B:EA:59:4F:37:C8:75:C9:28:D3:02:44:FE:16:F4:78:4B:C1:E4:45:A8:8A:EA` |
| OAuth Web client ID | `420034247463-2ipltvqsfcuq0fmihonkg5e863hpulbh.apps.googleusercontent.com` |
| OAuth Android client ID | `420034247463-8kpeit230toi7svcv86qse062s4m2ebu.apps.googleusercontent.com` |
| Redirect (Web) | `https://dcbpqkabfkcodwakgykl.supabase.co/auth/v1/callback` |

Keystore debug por defecto (`%USERPROFILE%\.android\debug.keystore`). El `build.gradle.kts` de release también usa signing **debug** por ahora.

Recalcular SHA-1:

```powershell
keytool -list -v -alias androiddebugkey -keystore "$env:USERPROFILE\.android\debug.keystore" -storepass android -keypass android
```

---

## Estado configuración (2026-11-28)

- [x] OAuth consent screen (app **Melodix**, audiencia External, estado **Prueba**)
- [x] Cliente OAuth **Web** + redirect Supabase
- [x] Cliente OAuth **Android** (package + SHA-1 debug)
- [x] `GOOGLE_WEB_CLIENT_ID` en `melodix_flutter/.env` (gitignored)
- [x] Supabase Auth → Google **ENABLED** (Web + Android client IDs + Web secret)

### Pendiente humano (mínimo)

1. Reinicia la app: `cd melodix_flutter && flutter run`
2. Auth → **Continuar con Google** → cuenta de prueba → shell + Perfil autenticado.

Test user ya añadido en Audience (consent **Prueba**): `ivanmarrtin2703@gmail.com`.  
Si usas otro Gmail en el emulador, añádelo en [Público / Audience](https://console.cloud.google.com/auth/audience?project=fabled-buckeye-516011-g2).

Opcional: si falla por nonce, en Supabase Google provider activa **Skip nonce checks** y guarda.

Cuando publiques release firmado con otro keystore / Play App Signing, añade otro cliente Android (o otra huella SHA-1) con ese certificado.

---

## `.env` del cliente Flutter

```env
GOOGLE_WEB_CLIENT_ID=420034247463-2ipltvqsfcuq0fmihonkg5e863hpulbh.apps.googleusercontent.com
```

No hace falta `google-services.json` para este flujo nativo con `serverClientId`.

**Nunca** commits del Client Secret ni `service_role`.

## Apple (iOS, más adelante)

- En Android **no** se muestra el botón (opción B).
- Cuando toque iOS: Apple Developer + Supabase Provider Apple + Capabilities Sign in with Apple.
- El código Flutter (`sign_in_with_apple` + `signInWithIdToken`) ya está cableado y solo se muestra en iOS.
