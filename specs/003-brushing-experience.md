# SPEC-003 — Experiencia de cepillado guiado

| Campo | Valor |
|---|---|
| Identificador | SPEC-003 |
| Nombre | Experiencia de cepillado guiado |
| Versión | 1.0.0 |
| Estado de la especificación | Aprobada por el estudiante |
| Estado de implementación | Código implementado; despliegue y validación física pendientes |
| Fecha | 2026-11-30 |
| Requerimientos relacionados | RF-05, RF-06 y RF-07 |
| Interfaces relacionadas | SPEC-004 para evidencia y SPEC-005 para historial |

## 1. Objetivo y descripción

Permitir que un apoderado autenticado inicie una sesión de cepillado para uno de sus perfiles infantiles y que el niño reciba una guía visual de aproximadamente dos minutos. La guía debe explicar el movimiento de barrido y orientar al niño por zonas de la boca.

La sesión debe guardarse en Cloud Firestore con su perfil infantil, apoderado, fecha y hora de inicio, duración, estado y resultado de evidencia. No se utilizarán datos simulados como sustituto de Firebase.

## 2. Actores

- **Apoderado autenticado:** selecciona el perfil infantil, inicia o reanuda la sesión y supervisa el uso del dispositivo.
- **Niño:** sigue la guía y utiliza el dispositivo durante el cepillado. No posee ni necesita credenciales propias.
- **Sistema HappyBee:** controla la secuencia, el temporizador, el estado y la persistencia de la sesión.
- **Firebase Auth y Cloud Firestore:** proporcionan identidad, autorización y persistencia real.

## 3. Alcance

### Incluye

- Selección de un perfil infantil perteneciente al apoderado autenticado.
- Creación de una única sesión activa por operación de inicio.
- Guía visual de seis etapas de veinte segundos, con una duración total aproximada de 120 segundos.
- Indicaciones visuales del movimiento de barrido y de la zona correspondiente.
- Estado visible de la etapa y del tiempo restante.
- Integración con la oportunidad aleatoria de fotografía definida en SPEC-004.
- Finalización idempotente y persistencia de la sesión.
- Recuperación de una sesión activa después de cerrar y volver a abrir la aplicación.

### No incluye

- Cuenta o inicio de sesión independiente para el niño.
- Evaluación odontológica, puntaje de calidad o diagnóstico mediante fotografías.
- Reconocimiento facial, análisis de imágenes o inteligencia artificial.
- Historial detallado y estadísticas, que se especificarán en SPEC-005.
- Funcionamiento sin conexión presentado como si los datos ya estuvieran guardados en Firebase.

## 4. Precondiciones y dependencias

1. Existe una sesión válida de apoderado en Firebase Authentication.
2. El perfil infantil seleccionado existe en `perfiles_infantiles` y su `apoderadoUid` coincide con el UID autenticado.
3. Firestore y las reglas de seguridad correspondientes están habilitados.
4. El dispositivo dispone de conexión para crear y finalizar la sesión remota.
5. La autorización y captura de evidencia dependen de SPEC-004; la denegación de cámara no impide completar la guía ni finalizar la sesión.

## 5. Modelo de datos propuesto

Colección: `brushing_sessions/{sessionId}`.

| Campo | Tipo | Regla principal |
|---|---|---|
| `childId` | string | Perfil infantil existente y perteneciente al apoderado |
| `apoderadoUid` | string | Debe coincidir con `request.auth.uid` |
| `fecha` | timestamp | Fecha y hora de inicio; evita duplicar una hora en texto |
| `finalizadaEn` | timestamp o null | Se completa al finalizar |
| `duracionSegundos` | number | Duración entera no negativa; cero mientras está en curso |
| `estado` | string | `en_curso` o `finalizada` |
| `momentoCapturaSegundos` | number | Segundo aleatorio reservado para SPEC-004 |
| `evidenciaUrl` | string o null | Referencia `gs://` restringida; nunca una URL pública |
| `estadoEvidencia` | string | `pendiente`, `obtenida` o `no_obtenida` |
| `motivoEvidencia` | string o null | Motivo cuando no se obtiene evidencia |
| `creadoEn` | timestamp | Marca de servidor de creación |
| `actualizadoEn` | timestamp | Marca de servidor de última actualización |

El documento de referencia de la pauta denomina `duracion` a la duración. La implementación propone `duracionSegundos` para explicitar la unidad y evitar ambigüedades; esta adaptación deberá reflejarse en `docs/database-model.md`.

## 6. Flujo principal

1. El apoderado abre un perfil infantil y selecciona **Iniciar cepillado**.
2. La aplicación explica la duración aproximada, las etapas y la posible solicitud de evidencia descrita en SPEC-004.
3. Después de la autorización informada, el apoderado confirma el inicio.
4. La aplicación genera un `sessionId` y un único `momentoCapturaSegundos`, deshabilita acciones repetidas de inicio y crea el documento con estado `en_curso` en Firestore. El momento aleatorio se conserva aunque finalmente no exista permiso para usarlo.
5. La guía ejecuta seis etapas visuales de veinte segundos:
   - zona superior derecha;
   - zona superior izquierda;
   - zona inferior derecha;
   - zona inferior izquierda;
   - superficies de masticación;
   - repaso visual de superficies externas e internas.
6. Cada etapa muestra la zona, una representación visual del movimiento de barrido y el tiempo restante.
7. En el segundo aleatorio definido por SPEC-004, la guía presenta la oportunidad de evidencia si el permiso y la cámara están disponibles.
8. Al completar la guía, la aplicación habilita **Finalizar cepillado**.
9. La finalización registra `finalizadaEn`, la duración real, el estado `finalizada` y el resultado de evidencia.
10. La aplicación muestra la confirmación y la sesión queda disponible para el historial del apoderado.

## 7. Flujos alternativos y errores

### 7.1 Doble acción de inicio

- El botón queda deshabilitado mientras se procesa la primera acción.
- Un reintento de red reutiliza el mismo `sessionId`; no crea otra sesión.
- Si ya existe una sesión `en_curso` para ese perfil, la aplicación la reanuda en lugar de iniciar una paralela.

### 7.2 Cierre o interrupción de la aplicación

- La sesión `en_curso` permanece en Firestore.
- Al volver a abrir la aplicación con la misma cuenta, el usuario puede reanudarla o finalizarla.
- Si el momento aleatorio de captura ya pasó, no se genera un segundo momento ni se habilita una captura fuera del flujo activo.
- La duración registrada corresponde al tiempo transcurrido entre inicio y finalización; una interrupción no se presenta como una guía exacta de dos minutos.

### 7.3 Permiso denegado o cámara no disponible

- La guía continúa sin fotografía.
- Al finalizar, `estadoEvidencia` será `no_obtenida` y `motivoEvidencia` identificará la causa.
- La sesión se guarda normalmente.

### 7.4 Error de red al crear

- No se muestra una sesión como iniciada remotamente.
- Se ofrece reintentar con el mismo identificador de operación.

### 7.5 Error al finalizar o subir evidencia

- La pantalla conserva el `sessionId` y permite reintentar.
- La finalización se ejecuta mediante transacción sobre la misma sesión.
- Si otra ejecución ya la finalizó, el servicio la reconoce como finalizada y no crea un documento nuevo.

## 8. Reglas de negocio y restricciones

- **RN-003-01:** solo un apoderado propietario puede iniciar, leer, actualizar o finalizar una sesión.
- **RN-003-02:** `childId` y `apoderadoUid` no pueden modificarse después de crear la sesión.
- **RN-003-03:** la duración de referencia es 120 segundos, dividida en seis etapas de veinte segundos.
- **RN-003-04:** la guía debe incluir texto y elementos visuales; no basta una pantalla con un temporizador.
- **RN-003-05:** la técnica debe mostrar explícitamente el movimiento de barrido y la orientación por zonas.
- **RN-003-06:** una acción de finalizar produce como máximo una transición a `finalizada` y nunca duplica la sesión.
- **RN-003-07:** solo una transición desde `en_curso` permite finalizar; las reglas remotas deben impedir cambios posteriores de propietario o de datos de inicio.
- **RN-003-08:** la falta de evidencia no impide finalizar ni persistir la sesión.
- **RN-003-09:** no se aceptan datos locales simulados como evidencia de una sesión guardada.
- **RN-003-10:** las demostraciones utilizarán perfiles y datos ficticios, sin datos personales reales de menores.

## 9. Criterios de aceptación verificables

| ID | Criterio | Verificación principal |
|---|---|---|
| CA-003-01 | Al iniciar se crea una sesión `en_curso` asociada al niño y apoderado autenticados | Prueba de integración con Firestore |
| CA-003-02 | La guía presenta seis etapas visuales que suman aproximadamente 120 segundos | Prueba del controlador y demostración en dispositivo |
| CA-003-03 | La interfaz enseña barrido y zonas, con etapa y tiempo visibles | Prueba de widgets y capturas |
| CA-003-04 | Fecha, hora, duración, estado y asociación infantil quedan persistidos | Consulta Firestore y prueba de reinicio |
| CA-003-05 | Cerrar y abrir la aplicación no elimina ni duplica una sesión activa | Prueba de integración y demostración |
| CA-003-06 | Dos acciones de finalizar generan una sola sesión y una sola transición final | Prueba concurrente/transaccional |
| CA-003-07 | Un apoderado no puede leer ni modificar sesiones de otro | Pruebas de Security Rules |
| CA-003-08 | Sin permiso o con falla de cámara, la sesión finaliza indicando ausencia de evidencia | Pruebas conjuntas con SPEC-004 |
| CA-003-09 | Un error de red no se presenta como guardado exitoso | Prueba de manejo de errores |

## 10. Tareas derivadas

| Tarea | Descripción | Criterios relacionados |
|---|---|---|
| T-003-01 | Crear modelo, servicio y colección `brushing_sessions` | CA-003-01, CA-003-04 |
| T-003-02 | Implementar controlador de guía con tiempo y aleatoriedad inyectables | CA-003-02, CA-003-06 |
| T-003-03 | Construir pantallas de inicio, guía y finalización | CA-003-02, CA-003-03 |
| T-003-04 | Incorporar recursos visuales de zonas y movimiento de barrido | CA-003-03 |
| T-003-05 | Implementar inicio/reintento y recuperación de sesión activa | CA-003-01, CA-003-05 |
| T-003-06 | Implementar finalización transaccional e idempotente | CA-003-06, CA-003-09 |
| T-003-07 | Actualizar reglas Firestore y pruebas de propiedad | CA-003-07 |
| T-003-08 | Integrar el contrato de evidencia definido en SPEC-004 | CA-003-08 |
| T-003-09 | Ejecutar pruebas y recopilar evidencias de demostración | Todos |

## 11. Casos de prueba relacionados

| Caso | Tipo | Resultado esperado y evidencia |
|---|---|---|
| CP-003-01 | Unitaria | Controlador con reloj falso ejecuta seis etapas de veinte segundos |
| CP-003-02 | Widget | Cada etapa muestra zona, instrucción de barrido y tiempo |
| CP-003-03 | Integración | Crear una sesión guarda todos los campos obligatorios en Firestore |
| CP-003-04 | Integración | Reintentar inicio con el mismo ID conserva un único documento |
| CP-003-05 | Integración | Dos finalizaciones concurrentes no duplican documentos ni cambios |
| CP-003-06 | Security Rules | Lectura y escritura cruzada entre dos apoderados son denegadas |
| CP-003-07 | Integración | Reiniciar la aplicación recupera la sesión activa sin crear otra |
| CP-003-08 | Error | Red no disponible produce mensaje y opción de reintento, no éxito falso |
| CP-003-09 | Manual física | Recorrido completo de dos minutos con capturas y registro Firestore |

## 12. Evidencias requeridas para cerrar la especificación

- Pruebas automatizadas CP-003-01 a CP-003-08 aprobadas.
- Video o secuencia de capturas de la guía completa en Android.
- Documento Firestore ficticio que demuestre asociación, fecha, duración y estado.
- Demostración de doble pulsación de finalización sin duplicados.
- Resultado de las pruebas de acceso denegado entre dos apoderados ficticios.

## 13. Trazabilidad

| Requerimiento | Especificación y tareas | Pruebas/evidencias |
|---|---|---|
| RF-05 | SPEC-003: T-003-01, T-003-05 y T-003-06 | CP-003-03 a CP-003-08 |
| RF-06 | SPEC-003: T-003-02 y T-003-03 | CP-003-01, CP-003-02 y CP-003-09 |
| RF-07 | SPEC-003: T-003-03 y T-003-04 | CP-003-02 y CP-003-09 |

> La especificación se considerará aprobada solo después de la revisión del estudiante/docente. Las casillas funcionales no deben marcarse como completadas hasta contar con las evidencias indicadas.
