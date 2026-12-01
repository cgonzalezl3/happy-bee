# Instalación — Happy Bee

## Requisitos

- Flutter 3.47.7 o compatible.
- Dart 3.10 o superior.
- Android SDK 37 para compilar.
- JDK 17 o el JDK compatible incluido en Android Studio.
- Un emulador o teléfono Android. La cámara debe probarse en un teléfono físico.
- Acceso al proyecto Firebase `flutter-nube-17ebe` o una configuración propia.

## Dependencias principales

- `firebase_core`, `firebase_auth`, `cloud_firestore` y `firebase_storage`.
- `camera` y `permission_handler`.
- `flutter_localizations`.

## Configuración

1. Abre la raíz del repositorio en VS Code o Android Studio.
2. Ejecuta:

   ```powershell
   flutter pub get
   ```

3. Conserva una configuración coherente entre:
   - `lib/firebase_options.dart`;
   - `android/app/google-services.json`;
   - `applicationId` de `android/app/build.gradle.kts`;
   - aplicación Android registrada en Firebase.
4. Habilita Authentication con correo/contraseña y Firestore.
5. Activa Firebase Storage y publica después de revisar `firestore.rules` y `storage.rules`.

## Ejecutar

```powershell
flutter analyze
flutter test
flutter run
```

Para las demostraciones usa exclusivamente cuentas, perfiles y fotografías ficticias.

## Generar release

La firma requiere archivos locales que no se distribuyen en el repositorio:

```text
.secrets/happybee-upload.keystore
android/key.properties
```

`key.properties` debe contener localmente:

```properties
storeFile=../../.secrets/happybee-upload.keystore
storePassword=<contraseña-local>
keyAlias=happybee
keyPassword=<contraseña-local>
```

Nunca agregues esos archivos ni las contraseñas a Git. Con una clave propia configurada:

```powershell
flutter build apk --release
flutter build appbundle --release
```

Verifica los artefactos con `apksigner verify` y `jarsigner -verify`. Los resultados de la versión 1.0.0+1 están en `docs/release-verification.md`.
