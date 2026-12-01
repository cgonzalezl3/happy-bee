# HappyBee

Aplicación Flutter para apoderados y guía de cepillado dental infantil. Los perfiles infantiles no tienen correo, contraseña ni cuenta propia de Firebase Auth: el apoderado autenticado selecciona un perfil y entrega el dispositivo al niño.

## Repositorio y release

- Repositorio público: https://github.com/cgonzalezl3/happy-bee
- Release `v1.0.0`: https://github.com/cgonzalezl3/happy-bee/releases/tag/v1.0.0
- Binarios publicados: `app-release.apk` y `app-release.aab`, cuyos hashes coinciden con `docs/release-verification.md`.

## Tecnologías y requisitos

- Flutter y Dart con Material 3.
- Firebase Authentication, Cloud Firestore y Firebase Storage.
- Android SDK 37, JDK compatible y cámara física para la validación final.
- Arquitectura por pantallas, modelos, servicios y widgets compartidos.
- Pruebas con `flutter_test` y `fake_cloud_firestore`.

Documentación complementaria: `docs/architecture.md`, `docs/database-model.md`, `docs/installation.md`, `docs/user-manual.md`, `docs/store-listing.md` y `docs/release-verification.md`.

## Funcionalidad actual

### Cuenta y perfiles

- Registro, inicio y cierre de sesión con Firebase Authentication.
- Persistencia de la sesión mediante Firebase Auth.
- Perfil del apoderado en `usuarios/{uid}`.
- Creación, consulta y actualización de perfiles en `perfiles_infantiles/{id}`.
- Listado reactivo limitado a los perfiles del apoderado autenticado.
- Edad calculada desde la fecha de nacimiento, sin almacenar una copia que quede obsoleta.

### Cepillado y evidencia — código implementado, validación remota/física pendiente

- Sesiones en `brushing_sessions/{sessionId}` con asociación, fecha, duración, estado y evidencia.
- Guía visual de seis etapas de veinte segundos, con movimiento de barrido y orientación por zonas.
- Explicación previa y solicitud del permiso `CAMERA` de Android.
- Oportunidad aleatoria única entre los segundos 30 y 100.
- Captura mediante cámara real, sin opción de galería ni imágenes precargadas.
- Ruta única de Storage por sesión y referencia `gs://` en Firestore.
- Continuación sin evidencia por denegación, omisión o falla técnica.
- Reanudación de una sesión activa y finalización transaccional idempotente.

Las especificaciones aprobadas están en:

- `specs/003-brushing-experience.md`.
- `specs/004-camera-evidence.md`.

> RF-08 todavía no debe marcarse como demostrado: falta activar Storage, publicar las reglas nuevas y probar el flujo en un teléfono Android físico.

## Identidad visual

- Paleta corporativa completa aplicada en `lib/theme/app_theme.dart`.
- Logotipo principal de bienvenida: `assets/brand/logo/happy_bee_logo2.png`.
- Logotipo compacto para encabezados: `assets/brand/logo/happ_bee_logo.png`.
- Louis George Café Bold integrada para títulos y Heatwood incorporada para aplicaciones de marca.
- Manual disponible en `assets/brand/brand-guidelines.md`.
- Icono RGB de 512 × 512 en `assets/play-store/icon-512.png` e imagen destacada de 1024 × 500 en `assets/play-store/feature-graphic-1024x500.png`; recursos Android y pantalla nativa de arranque actualizados.
- Capturas técnicas de bienvenida y registro en `assets/screenshots/`.

La licencia de Heatwood debe verificarse antes de una publicación comercial, como se documenta en `assets/brand/typography/README.md`.

## Configuración de Firebase

La aplicación Android está vinculada al proyecto `flutter-nube-17ebe`:

- `applicationId`: `com.example.flutter_nube`.
- Configuración nativa: `android/app/google-services.json`.
- Opciones Flutter: `lib/firebase_options.dart`.
- Proyecto predeterminado de Firebase CLI: `.firebaserc`.
- Authentication con correo/contraseña habilitado y verificado.

Si cambias el proyecto o el paquete Android, vuelve a generar la configuración con FlutterFire CLI.

### Pendiente para cepillado y cámara

1. Firebase informó que **Storage todavía no está configurado**. Actívalo desde la consola:

   ```text
   https://console.firebase.google.com/project/flutter-nube-17ebe/storage
   ```

2. Revisa las reglas remotas antes de reemplazarlas. Las reglas publicadas anteriormente cubrían usuarios y perfiles; las versiones locales añaden `brushing_sessions` y evidencia.
3. Después de activar Storage y autorizar el despliegue, valida y publica:

   ```powershell
   .\.tools\firebase\firebase.exe deploy --only firestore:rules,storage --dry-run --project flutter-nube-17ebe
   .\.tools\firebase\firebase.exe deploy --only firestore:rules,storage --project flutter-nube-17ebe
   ```

Firebase CLI está instalado localmente en `.tools/firebase/`; esa carpeta está excluida de Git. Para las demostraciones utiliza exclusivamente perfiles, datos y fotografías ficticias, sin datos personales reales de menores.

## Ejecutar y verificar

El proyecto compila Android con SDK 37 por el requisito de `permission_handler_android`.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

APK de depuración:

```powershell
flutter build apk --debug
```

Artefactos release firmados:

```powershell
flutter build apk --release
flutter build appbundle --release
```

La versión 1.0.0+1 fue firmada, verificada, instalada y abierta en el emulador. Consulta hashes, certificado y alcance en `docs/release-verification.md`. El keystore y `key.properties` permanecen fuera del control de versiones.

## Verificación actual

- `flutter analyze`: sin problemas.
- `flutter test`: **32 pruebas aprobadas**.
- `flutter build apk --debug`: compilación correcta.
- Reglas nuevas de Firestore: compilación remota validada con `--dry-run`.
- Reglas de Storage: creadas localmente; validación bloqueada hasta activar Storage.
- Cámara real y evidencia end-to-end: pendientes de teléfono Android físico y activación remota.

Las pruebas cubren modelos, serialización, etapas de 120 segundos, aleatoriedad, persistencia, reanudación, propiedad, finalización idempotente, metadatos de evidencia y widgets de la guía. Las pruebas con `fake_cloud_firestore` no sustituyen la demostración final con servicios Firebase reales.
