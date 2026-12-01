# Plan de pruebas — SPEC-003 y SPEC-004

Versión: 1.0.0  
Fecha de actualización: 2026-11-30

## Verificaciones ejecutadas

- `flutter analyze`: sin problemas.
- `flutter test`: 32 pruebas aprobadas.
- `flutter build apk --debug`: APK generado correctamente.
- `firestore.rules`: compilación remota validada con `--dry-run`.
- `storage.rules`: pendiente porque Firebase Storage todavía no está activado.

## Pruebas automatizadas vinculadas

| Caso | Archivo o cobertura actual | Estado |
|---|---|---|
| CP-003-01 | `brushing_stage_test.dart`: seis etapas y 120 segundos | Aprobada |
| CP-003-02 | `brushing_guide_screen_test.dart`: etapa, zona, barrido y tiempo | Aprobada |
| CP-003-03 | `brushing_service_test.dart`: creación y campos persistidos | Aprobada con Firestore ficticio de prueba |
| CP-003-04 | Reintento con `sesion-1` conserva un único documento | Aprobada con Firestore ficticio de prueba |
| CP-003-05 | Doble finalización conserva una sesión y duración | Aprobada con Firestore ficticio de prueba |
| CP-003-06 | Servicio rechaza lectura de otro apoderado; reglas nuevas compilan | Parcial: falta prueba con reglas desplegadas |
| CP-003-07 | `sesionActivaPara` recupera la sesión existente | Aprobada con Firestore ficticio de prueba |
| CP-003-08 | Error remoto no se presenta como éxito | Implementado en UI; falta prueba física de red |
| CP-004-01 | `capture_random_test.dart` y persistencia del segundo | Aprobada |
| CP-004-02 | `brushing_intro_screen_test.dart`: explicación previa y denegación | Aprobada en widget |
| CP-004-03 | `BrushingSession.puedeCapturar` y validaciones del servicio | Aprobada en modelo/servicio |
| CP-004-04/05 | Ruta única y metadatos tras `registrarEvidencia` | Parcial: Storage real pendiente |
| CP-004-06/07 | Reglas de Storage y propiedad cruzada | Pendiente de activación y emulador/reglas remotas |

Las pruebas con `fake_cloud_firestore` verifican lógica local y no se presentan como sustituto de Firebase real.

## Matriz de demostración física pendiente

| Caso | Procedimiento resumido | Evidencia requerida | Estado |
|---|---|---|---|
| CP-003-09 | Completar la guía en Android y revisar Firestore | Video y documento de sesión ficticia | Pendiente |
| CP-004-08 | Explicación, permiso, cámara real, Storage y Firestore | Video y capturas de ambos servicios | Pendiente |
| CP-004-09 | Denegar permiso y finalizar | Video y campo `permiso_denegado` | Pendiente |
| CP-004-10 | Provocar falla controlada de cámara/subida | Video y estado `no_obtenida` | Pendiente |
| CP-004-11 | Cerrar y reabrir durante y después de la sesión | Reanudación y persistencia sin duplicados | Pendiente |
| CP-004-12 | Revisar que no exista galería ni imagen precargada | Video del flujo | Pendiente |
| Propiedad cruzada | Usar dos apoderados ficticios | Acceso ajeno denegado en Firestore y Storage | Pendiente |

## Datos de demostración

Solo se utilizarán perfiles, cuentas y fotografías ficticias. No se capturarán fotografías reales de menores ni datos personales reales para las pruebas.
