import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/models/brushing_session.dart';
import 'package:happy_bee/services/evidence_service.dart';

void main() {
  test('la ruta es única y contiene apoderado, niño y sesión', () {
    final sesion = BrushingSession(
      id: 'sesion-1',
      childId: 'nino-1',
      apoderadoUid: 'apoderado-1',
      fecha: DateTime(2026),
      momentoCapturaSegundos: 50,
      estadoEvidencia: EstadoEvidencia.pendiente,
    );

    expect(
      EvidenceService.rutaPara(sesion),
      'evidencias_cepillado/apoderado-1/nino-1/sesion-1.jpg',
    );
    expect(EvidenceService.maximoBytes, 5 * 1024 * 1024);
  });
}
