# SPEC-004 — Evidencia de cepillado mediante cámara

| Campo | Valor |
|---|---|
| Identificador | SPEC-004 |
| Nombre | Evidencia de cepillado mediante cámara |
| Versión | 1.0.0 |
| Estado de la especificación | Aprobada por el estudiante |
| Estado de implementación | Código implementado; activación de Storage y validación física pendientes |
| Fecha | 2026-11-30 |
| Requerimiento relacionado | RF-08 |
| Dependencias funcionales | SPEC-003; historial posterior en SPEC-005 |

## 1. Objetivo y descripción

Permitir que el niño capture una fotografía real del cepillado mediante la cámara de un dispositivo Android, únicamente mientras exista una sesión activa y después de recibir información y otorgar el permiso del sistema operativo.

La evidencia se almacenará en Firebase Storage con acceso restringido. Cloud Firestore conservará los metadatos y la referencia de la fotografía. La ausencia de permiso, una falla de cámara o un error de captura no impedirá finalizar y guardar la sesión.

## 2. Interpretación de “captura aleatoria”

Para esta especificación, **aleatoria significa que la oportunidad de fotografía se presenta en un momento aleatorio de la sesión**, no que se seleccione una imagen aleatoria del dispositivo.

- Se genera una única oportunidad entre los segundos 30 y 100 de la guía de 120 segundos.
- El valor se genera con una fuente aleatoria segura y se conserva para que una reanudación no produzca otra oportunidad.
- El niño presiona el botón de captura; no se toman fotografías ocultas ni automáticas.
- Solo se admite la cámara como origen. No se permite galería, imagen precargada, captura de pantalla ni animación como sustituto.

Esta interpretación debe confirmarse al aprobar la especificación.

## 3. Actores

- **Niño:** recibe la instrucción visible y toma la fotografía durante el cepillado.
- **Apoderado autenticado:** supervisa, acepta la explicación previa y es propietario de la sesión y la evidencia.
- **Sistema Android:** solicita y otorga o deniega el permiso `CAMERA` y proporciona la cámara real.
- **HappyBee:** controla la oportunidad, captura, carga, errores y finalización.
- **Firebase Storage y Firestore:** almacenan respectivamente el archivo y sus metadatos con autorización por propietario.

## 4. Precondiciones y dependencias

1. SPEC-003 proporciona el flujo de inicio y crea una sesión persistida con `sessionId` único. Antes de abrir la cámara o subir evidencia, esa sesión debe estar en estado `en_curso`.
2. La sesión y el perfil infantil pertenecen al apoderado autenticado.
3. Firebase Storage está habilitado en el mismo proyecto Firebase.
4. El manifiesto Android declara `android.permission.CAMERA` y la aplicación solicita el permiso en tiempo de ejecución.
5. Las dependencias propuestas son `camera` y `firebase_storage`, sujetas a validación de compatibilidad durante T-004-01.
6. La validación final se realiza en un teléfono Android físico con cámara operativa.

## 5. Modelo de almacenamiento propuesto

### 5.1 Archivo en Firebase Storage

Ruta única por sesión:

```text
evidencias_cepillado/{apoderadoUid}/{childId}/{sessionId}.jpg
```

Restricciones mínimas:

- El UID de la ruta debe coincidir con el usuario autenticado.
- El `sessionId` debe corresponder a una sesión del mismo apoderado y niño.
- La escritura solo se permite mientras la sesión está `en_curso`.
- La lectura se limita al apoderado propietario.
- Solo se admite `image/jpeg` y un tamaño máximo de 5 MiB.
- No se generan enlaces públicos permanentes ni se usan URLs con token como mecanismo de compartición.

### 5.2 Metadatos en `brushing_sessions/{sessionId}`

| Campo | Contenido |
|---|---|
| `evidenciaUrl` | Referencia `gs://bucket/evidencias_cepillado/.../{sessionId}.jpg` o null |
| `estadoEvidencia` | `pendiente`, `obtenida` o `no_obtenida` |
| `motivoEvidencia` | `permiso_denegado`, `error_camara`, `error_subida`, `omitida` o null |
| `capturaSolicitadaEn` | Primera presentación de la oportunidad, o null; evita generar otra al reanudar |
| `capturadaEn` | Marca de tiempo de la captura confirmada, o null |
| `evidenciaContentType` | `image/jpeg` cuando existe evidencia |
| `evidenciaTamanoBytes` | Tamaño del archivo cuando existe evidencia |

La referencia `gs://` identifica el recurso sin hacerlo público. La aplicación lo leerá mediante el SDK autenticado y las reglas de Storage.

## 6. Flujo principal

1. Antes de iniciar la sesión, la aplicación explica que se solicitará una fotografía en un momento aleatorio, su finalidad y que la sesión puede completarse sin evidencia.
2. El apoderado selecciona **Entiendo y continuar**; esta explicación se muestra antes del diálogo nativo del permiso.
3. La aplicación solicita el permiso `CAMERA` del sistema operativo.
4. Al crear la sesión se genera y conserva un único segundo aleatorio entre 30 y 100. Solo se utiliza para ofrecer captura si el permiso fue concedido; si fue denegado, el valor queda sin uso y no se vuelve a generar.
5. Al alcanzar ese segundo, la guía muestra **Momento de la foto** y abre una vista de cámara real, manteniendo asociado el `sessionId` activo.
6. El niño encuadra y presiona el botón de captura.
7. La aplicación valida que la sesión continúa `en_curso`, que el archivo es una fotografía recién capturada y que cumple tipo y tamaño.
8. La aplicación sube el archivo a la ruta única de Storage.
9. Una transacción de Firestore actualiza la misma sesión con `evidenciaUrl`, `estadoEvidencia=obtenida`, `capturadaEn` y metadatos.
10. Al terminar la guía, la finalización conserva la referencia y la sesión queda disponible para el historial.

## 7. Flujos alternativos y errores

### 7.1 Permiso denegado

- No se abre la cámara ni se insiste repetidamente con diálogos.
- Se ofrece continuar la guía sin evidencia.
- La sesión finaliza con `estadoEvidencia=no_obtenida`, `motivoEvidencia=permiso_denegado` y `evidenciaUrl=null`.

### 7.2 Permiso bloqueado permanentemente

- Se informa que puede habilitarse desde los ajustes de Android.
- Abrir ajustes es opcional; continuar sin evidencia siempre está disponible.

### 7.3 Falla o ausencia de cámara

- Se cierra de forma segura la vista de captura y se libera el controlador.
- La guía puede continuar y finalizarse con `motivoEvidencia=error_camara`.

### 7.4 El niño omite la fotografía

- Puede seleccionar **Continuar sin foto**.
- La sesión finaliza con `motivoEvidencia=omitida`.

### 7.5 Error de subida o de Firestore

- Se informa que la evidencia no fue confirmada y se permite reintentar con el mismo `sessionId` y la misma ruta.
- Un reintento no crea otra sesión ni otra fotografía en Storage.
- Si no se confirma la carga, la sesión puede finalizar con `estadoEvidencia=no_obtenida` y `motivoEvidencia=error_subida`.
- Un archivo no confirmado nunca se presenta en la interfaz como evidencia guardada.

### 7.6 Cierre y reapertura

- Se recuperan el identificador, segundo aleatorio y estado de la sesión.
- No se genera una segunda oportunidad si la primera ya ocurrió.
- Si existe evidencia confirmada, vuelve a mostrarse mediante acceso autenticado.

### 7.7 Intento fuera de una sesión activa

- No se muestra el botón de captura antes de iniciar ni después de finalizar.
- El servicio y las reglas deben rechazar la operación aunque se modifique o omita la interfaz.

## 8. Reglas de negocio y restricciones

- **RN-004-01:** no se accede a la cámara antes de mostrar la explicación previa.
- **RN-004-02:** toda captura requiere el permiso concedido por Android durante esa ejecución.
- **RN-004-03:** toda evidencia remota debe estar asociada a una sesión `en_curso` y a un `sessionId` válido.
- **RN-004-04:** solo se almacena una evidencia confirmada por sesión; los reintentos usan la misma ruta.
- **RN-004-05:** la oportunidad aleatoria se genera una sola vez por sesión.
- **RN-004-06:** no se acepta contenido de galería ni evidencia simulada.
- **RN-004-07:** el permiso denegado, la omisión o la falla técnica nunca impiden finalizar la sesión.
- **RN-004-08:** Storage y Firestore validan propiedad en el servidor; ocultar botones no constituye autorización.
- **RN-004-09:** no se utilizan URLs públicas para exponer fotografías.
- **RN-004-10:** las demostraciones deben usar fotografías y perfiles ficticios, sin recopilar imágenes ni datos personales reales de menores.
- **RN-004-11:** el controlador de cámara se libera al salir de la vista para evitar bloqueos y uso en segundo plano.

## 9. Criterios de aceptación verificables

| ID | Criterio | Verificación principal |
|---|---|---|
| CA-004-01 | La explicación previa aparece antes del diálogo de permiso de Android | Video en dispositivo físico |
| CA-004-02 | Con permiso, se captura una fotografía real durante una sesión activa | Prueba física y archivo en Storage |
| CA-004-03 | La oportunidad ocurre una sola vez dentro del intervalo aleatorio definido | Prueba unitaria e integración |
| CA-004-04 | No es posible capturar antes de iniciar o después de finalizar | Pruebas de servicio y reglas |
| CA-004-05 | La evidencia se guarda en Storage y sus metadatos en la misma sesión Firestore | Inspección de ambos servicios |
| CA-004-06 | Otro apoderado no puede leer ni escribir la evidencia | Pruebas de Storage y Firestore Rules |
| CA-004-07 | Permiso denegado permite finalizar con ausencia de evidencia y su motivo | Prueba física y documento Firestore |
| CA-004-08 | Falla de cámara permite finalizar sin evidencia y sin cerrar la aplicación | Prueba de error controlado |
| CA-004-09 | Reintentar no duplica sesión ni archivo | Pruebas de integración e idempotencia |
| CA-004-10 | La evidencia persiste y puede consultarse después de cerrar y reabrir | Prueba de reinicio en Android |
| CA-004-11 | No se aceptan imágenes de galería o precargadas como evidencia | Revisión de flujo y demostración |
| CA-004-12 | La evidencia no es accesible públicamente sin autenticación autorizada | Prueba de acceso y revisión de reglas |

## 10. Tareas derivadas

| Tarea | Descripción | Criterios relacionados |
|---|---|---|
| T-004-01 | Incorporar dependencias, permiso Android y configuración de Storage | CA-004-01, CA-004-02 |
| T-004-02 | Implementar servicio de permisos y explicación previa | CA-004-01, CA-004-07 |
| T-004-03 | Implementar generador aleatorio inyectable y estado de oportunidad | CA-004-03 |
| T-004-04 | Construir vista de cámara real y ciclo de vida del controlador | CA-004-02, CA-004-08, CA-004-11 |
| T-004-05 | Implementar carga restringida y reintentos con ruta única | CA-004-05, CA-004-09 |
| T-004-06 | Guardar metadatos y estados de evidencia en Firestore | CA-004-05, CA-004-07, CA-004-10 |
| T-004-07 | Crear y validar reglas de Storage y su relación con la sesión | CA-004-04, CA-004-06, CA-004-12 |
| T-004-08 | Implementar alternativas de denegación, omisión y error | CA-004-07, CA-004-08 |
| T-004-09 | Ejecutar pruebas físicas y recopilar evidencias | Todos |

## 11. Casos de prueba relacionados

| Caso | Tipo | Resultado esperado y evidencia |
|---|---|---|
| CP-004-01 | Unitaria | Con aleatoriedad controlada, el segundo está entre 30 y 100 y no cambia al reanudar |
| CP-004-02 | Widget | La explicación previa se muestra antes de invocar el permiso |
| CP-004-03 | Servicio | Captura con sesión inexistente o finalizada es rechazada |
| CP-004-04 | Integración | Una carga válida produce un archivo y una única sesión con metadatos coherentes |
| CP-004-05 | Integración | Reintentos usan el mismo `sessionId` y la misma ruta de Storage |
| CP-004-06 | Storage Rules | Escritura con otro UID, tipo incorrecto o archivo mayor de 5 MiB es denegada |
| CP-004-07 | Storage/Firestore Rules | Otro apoderado no puede leer archivo ni metadatos |
| CP-004-08 | Física Android | Permiso concedido: video de explicación, diálogo, cámara y fotografía real |
| CP-004-09 | Física Android | Permiso denegado: la guía termina y Firestore registra `permiso_denegado` |
| CP-004-10 | Física Android | Falla simulada/controlada de cámara: la aplicación continúa sin bloquearse |
| CP-004-11 | Física Android | Cerrar y reabrir conserva evidencia y estado de la sesión |
| CP-004-12 | Manual | No existe opción de galería ni imagen precargada en el flujo de evidencia |

## 12. Evidencias requeridas para cerrar la especificación

- Pruebas automatizadas CP-004-01 a CP-004-07 aprobadas.
- Video de CP-004-08 y CP-004-09 en teléfono Android físico.
- Capturas del archivo ficticio en Storage y del documento asociado en Firestore.
- Prueba de acceso denegado con una segunda cuenta ficticia.
- Demostración de persistencia después de cerrar y abrir HappyBee.
- Confirmación de que ninguna evidencia tiene URL pública permanente.

## 13. Trazabilidad

| Requerimiento | Especificación y tareas | Pruebas/evidencias |
|---|---|---|
| RF-08 | SPEC-004: T-004-01 a T-004-09 | CP-004-01 a CP-004-12 |
| Finalización sin evidencia de RF-05/RF-08 | SPEC-003 T-003-06 y SPEC-004 T-004-08 | CP-003-05, CP-004-09 y CP-004-10 |
| Propiedad de registros | SPEC-003 T-003-07 y SPEC-004 T-004-07 | CP-003-06, CP-004-06 y CP-004-07 |

> La especificación se considerará aprobada solo después de la revisión del estudiante/docente. RF-08 permanece pendiente hasta implementar y demostrar todos los criterios obligatorios.
