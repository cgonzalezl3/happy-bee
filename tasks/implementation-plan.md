# Plan de implementación — SPEC-003 y SPEC-004

Versión: 1.0.0  
Fecha de actualización: 2026-11-30

## Estado general

Las especificaciones fueron aprobadas por el estudiante. El código local está implementado y compila; la activación de Storage, el despliegue de reglas nuevas y la demostración física siguen pendientes.

| Tarea | Estado | Resultado o pendiente |
|---|---|---|
| T-003-01 | Implementada localmente | `BrushingSession` y `BrushingService` con colección `brushing_sessions` |
| T-003-02 | Implementada localmente | Seis etapas, reloj y segundo aleatorio inyectable |
| T-003-03 | Implementada localmente | Pantallas de preparación, guía y finalización |
| T-003-04 | Implementada localmente | `BrushingVisual` con zonas y flecha de barrido |
| T-003-05 | Implementada localmente | Reintento con ID y recuperación de sesión activa |
| T-003-06 | Implementada localmente | Finalización mediante transacción e idempotencia |
| T-003-07 | Validación sintáctica aprobada | Reglas nuevas compilan con `--dry-run`; falta despliegue |
| T-003-08 | Implementada localmente | Contrato de evidencia integrado a la guía |
| T-003-09 | Pendiente | Demostración completa y evidencias en dispositivo |
| T-004-01 | Implementada localmente | Dependencias, permiso Android y cliente Storage; activación remota pendiente |
| T-004-02 | Implementada localmente | Explicación previa y solicitud de permiso |
| T-004-03 | Implementada localmente | Segundo aleatorio persistido entre 30 y 100 |
| T-004-04 | Implementada localmente | Vista `CameraPreview`, captura JPEG y liberación del controlador |
| T-004-05 | Implementada localmente | Ruta única y reintentos sobre la misma sesión |
| T-004-06 | Implementada localmente | Metadatos y estados de evidencia en Firestore |
| T-004-07 | Pendiente de activación | `storage.rules` creado; Storage aún no está configurado en Firebase |
| T-004-08 | Implementada localmente | Denegación, omisión, error de cámara y error de subida |
| T-004-09 | Pendiente | Pruebas físicas y captura de evidencias de evaluación |

## Secuencia pendiente

1. Activar Firebase Storage en el proyecto existente.
2. Revisar las reglas remotas y autorizar el despliegue de `firestore.rules` y `storage.rules`.
3. Ejecutar el flujo con dos cuentas y perfiles completamente ficticios.
4. Probar permiso concedido, denegado, falla de cámara, reintento y persistencia.
5. Guardar capturas/video y resultados en el plan de pruebas.
6. Cambiar el estado de RF-05 a RF-08 a demostrado solo cuando las evidencias estén completas.
