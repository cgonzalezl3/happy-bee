# Modelo de datos — Happy Bee

Versión: 1.0.0  
Actualización: 2026-12-01

## Adaptaciones del modelo de referencia

La pauta permite adaptar el modelo si se documenta y justifica. Happy Bee utiliza nombres explícitos en español para `users` y `children`, y almacena `fechaNacimiento` en lugar de una edad duplicada. La edad se calcula en la aplicación para evitar que quede obsoleta.

## `usuarios/{uid}`

| Campo | Tipo | Descripción |
|---|---|---|
| `uid` | string | Igual al UID de Firebase Auth y al ID del documento |
| `rol` | string | Siempre `apoderado` |
| `nombre` | string | Nombre del apoderado |
| `apellido` | string | Apellido del apoderado |
| `correo` | string | Correo normalizado en minúsculas |
| `rut` | string | Identificación registrada por el apoderado |
| `telefono` | string | Teléfono de contacto |
| `creadoEn` | timestamp | Creación con hora del servidor |

Solo el propietario puede crear y leer su documento. La actualización y eliminación no están habilitadas en el alcance actual.

## `perfiles_infantiles/{perfilId}`

| Campo | Tipo | Descripción |
|---|---|---|
| `apoderadoUid` | string | Propietario del perfil |
| `nombre` | string | Nombre ficticio en demostraciones |
| `apellido` | string | Apellido ficticio en demostraciones |
| `fechaNacimiento` | string | Fecha ISO `AAAA-MM-DD` |
| `sexo` | string | `Femenino`, `Masculino` u `Otro` |
| `creadoEn` | timestamp | Creación con hora del servidor |
| `actualizadoEn` | timestamp | Última actualización |

La propiedad se conserva al editar. El campo `avatar` del modelo de referencia no se utiliza actualmente: los perfiles muestran una inicial y no recopilan fotografías de identificación de menores.

## `brushing_sessions/{sessionId}`

| Campo | Tipo | Descripción |
|---|---|---|
| `childId` | string | Perfil infantil asociado |
| `apoderadoUid` | string | Propietario de la sesión |
| `fecha` | timestamp | Fecha y hora de inicio |
| `finalizadaEn` | timestamp/null | Finalización o null mientras está activa |
| `duracionSegundos` | number | Duración en segundos; explicita la unidad de `duracion` |
| `estado` | string | `en_curso` o `finalizada` |
| `momentoCapturaSegundos` | number | Oportunidad aleatoria entre 30 y 100 |
| `evidenciaUrl` | string/null | Referencia privada `gs://` o null |
| `estadoEvidencia` | string | `pendiente`, `obtenida` o `no_obtenida` |
| `motivoEvidencia` | string/null | `permiso_denegado`, `error_camara`, `error_subida` u `omitida` |
| `capturaSolicitadaEn` | timestamp/null | Primera presentación de la oportunidad |
| `capturadaEn` | timestamp/null | Confirmación de evidencia |
| `evidenciaContentType` | string/null | `image/jpeg` cuando existe archivo |
| `evidenciaTamanoBytes` | number/null | Tamaño entre 1 byte y 5 MiB |
| `creadoEn` | timestamp | Creación con hora del servidor |
| `actualizadoEn` | timestamp | Última actualización |

`childId`, `apoderadoUid`, `fecha`, `momentoCapturaSegundos` y `creadoEn` son inmutables después de crear la sesión. Solo una sesión `en_curso` admite actualizaciones y finalización.

## Firebase Storage

Ruta de evidencia:

```text
evidencias_cepillado/{apoderadoUid}/{childId}/{sessionId}.jpg
```

- Solo JPEG y máximo 5 MiB.
- Escritura solo durante `en_curso`.
- Lectura limitada al apoderado propietario.
- No se crean URLs públicas permanentes.

## Seguridad y privacidad

- `firestore.rules` restringe documentos por propietario y rol.
- `storage.rules` relaciona el archivo con la sesión y propietario en Firestore.
- Las demostraciones no deben incluir datos personales ni fotografías reales de menores.
- Credenciales, `key.properties`, keystores y cuentas de servicio se excluyen de Git.
