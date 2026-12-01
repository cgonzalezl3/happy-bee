# Arquitectura — Happy Bee

Versión: 1.0.0  
Actualización: 2026-12-01

## Visión general

Happy Bee utiliza Flutter con Material 3 y una arquitectura por pantallas, modelos, servicios y widgets compartidos. La autenticación pertenece exclusivamente al apoderado; los perfiles infantiles son documentos asociados a esa cuenta y no identidades independientes.

## Capas

### Presentación

- `lib/screens/`: bienvenida, autenticación, panel, perfiles, guía de cepillado y cámara.
- `lib/widgets/`: botones, campos, encabezados, logotipo y recursos visuales reutilizables.
- `lib/theme/`: paleta, tipografías y tema Material 3.
- `assets/`: logotipos, fuentes, material gráfico y capturas.

### Modelos

- `Usuario`: cuenta y perfil del apoderado.
- `PerfilInfantil`: datos administrados por el apoderado.
- `BrushingSession`: sesión, estados, duración y evidencia.
- `BrushingStage`: contenido de las seis etapas de la guía.

### Servicios

- `AuthService`: Firebase Authentication y perfil del apoderado.
- `ChildService`: creación, consulta y actualización de perfiles propios.
- `BrushingService`: inicio, reanudación, evidencia y finalización transaccional.
- `EvidenceService`: archivo JPEG y referencia privada en Firebase Storage.
- `CameraAccessService`: permiso de cámara del sistema operativo.

## Flujo de identidad y propiedad

1. Firebase Auth identifica al apoderado mediante UID.
2. `usuarios/{uid}` confirma el rol `apoderado`.
3. Cada perfil infantil y sesión contiene `apoderadoUid`.
4. Firestore Security Rules validan propiedad en lectura y escritura.
5. Storage Security Rules validan UID, niño, sesión, estado, tipo y tamaño del archivo.

## Flujo de cepillado y evidencia

1. El apoderado selecciona un perfil infantil.
2. La aplicación explica la guía y la evidencia antes de pedir permiso.
3. Firestore crea una sesión `en_curso` con un `sessionId` y segundo aleatorio persistentes.
4. La guía ejecuta seis etapas de veinte segundos.
5. La cámara solo se utiliza durante la sesión activa y con permiso concedido.
6. Storage guarda una única ruta por sesión; Firestore guarda su referencia `gs://`.
7. Una transacción finaliza la sesión una sola vez y conserva el resultado de evidencia.
8. La denegación, omisión o falla no impide guardar la finalización.

## Persistencia y errores

- Firebase Auth conserva la sesión del apoderado.
- Firestore conserva perfiles, sesiones activas y finalizadas.
- Los reintentos reutilizan identificadores y rutas para evitar duplicados.
- Los errores de red no se presentan como guardados exitosos.
- Las pruebas locales con `fake_cloud_firestore` no sustituyen la validación con Firebase real.

## Decisiones de alcance actual

- La activación de Storage y el despliegue de las reglas nuevas se realizan como pasos remotos separados.
- La validación de cámara requiere un teléfono Android físico.
- Historial, publicación comercial y defensa individual se mantienen como entregables posteriores.
