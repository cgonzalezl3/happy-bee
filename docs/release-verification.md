# Verificación de release — Happy Bee 1.0.0+1

Fecha: 2026-12-01

## Generación

```powershell
flutter build apk --release
flutter build appbundle --release
```

La configuración de `android/app/build.gradle.kts` utiliza la configuración `release` y no la clave de depuración. Las credenciales se leen desde `android/key.properties`, excluido de Git junto con `.secrets/`, `*.keystore` y `*.jks`.

## Artefactos

| Artefacto | Tamaño | SHA-256 |
|---|---:|---|
| `app-release.apk` | 56.785.512 bytes | `bb6b481b975c6ffb2a55ed45f903f40f210ab59d42c8e1e753ee6aa5ff0f3389` |
| `app-release.aab` | 58.009.198 bytes | `64d8db60e9d9ff730c6f7b8f5688e9d3bbf14898e0c84551b0419ea52c59efc2` |

## Verificación de firma

### APK

Comando:

```powershell
apksigner verify --verbose --print-certs app-release.apk
```

Resultado:

- Verificación general: correcta.
- APK Signature Scheme v2: `true`.
- Número de firmantes: 1.
- Algoritmo: RSA de 2048 bits.
- Certificado SHA-256: `245c252e46ca5cdcb78d4ff8e4493614eaeb2a3f30f0d5b8011606b3231af589`.

### AAB

Comando:

```powershell
jarsigner -verify -certs app-release.aab
```

Resultado: `jar verified.`

La herramienta informa que el certificado es autofirmado y no contiene timestamp, situación habitual en una clave local académica. No se presenta como un certificado emitido por una autoridad ni como revisión de Google Play.

## Instalación y arranque

1. Se reemplazó la copia de depuración del emulador porque utilizaba otra firma.
2. El APK release se instaló correctamente mediante `adb install`.
3. `MainActivity` arrancó en frío con estado `ok`.
4. La pantalla de bienvenida y la identidad se verificaron visualmente.

Evidencia: `assets/screenshots/release-welcome.png`.

## Alcance de la verificación

Esta verificación demuestra generación, firma, instalación y apertura de release. No reemplaza la activación de Firebase Storage, las pruebas de cámara en un teléfono físico ni la matriz funcional completa.

Ninguna contraseña, clave privada, keystore o archivo `key.properties` se incluye en esta evidencia.
