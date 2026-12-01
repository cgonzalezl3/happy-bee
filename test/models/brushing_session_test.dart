import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/models/brushing_session.dart';

void main() {
  final inicio = DateTime(2026, 11, 30, 20);

  BrushingSession sesion() => BrushingSession(
    id: 'sesion-1',
    childId: 'nino-1',
    apoderadoUid: 'apoderado-1',
    fecha: inicio,
    momentoCapturaSegundos: 45,
    estadoEvidencia: EstadoEvidencia.pendiente,
  );

  group('BrushingSession', () {
    test('presenta la captura solo dentro de la oportunidad activa', () {
      final actual = sesion();

      expect(actual.debePresentarCaptura(44), isFalse);
      expect(actual.debePresentarCaptura(45), isTrue);
      expect(actual.debePresentarCaptura(100), isTrue);
      expect(actual.debePresentarCaptura(120), isFalse);
    });

    test('no presenta otra oportunidad si ya fue solicitada', () {
      final actual = sesion().copyWith(capturaSolicitadaEn: inicio);

      expect(actual.debePresentarCaptura(50), isFalse);
    });

    test('no presenta captura si la sesión está finalizada', () {
      final actual = sesion().copyWith(estado: EstadoSesion.finalizada);

      expect(actual.debePresentarCaptura(50), isFalse);
      expect(actual.puedeCapturar, isFalse);
    });

    test('serializa y recupera los metadatos de la sesión', () {
      final original = sesion().copyWith(
        capturaSolicitadaEn: inicio.add(const Duration(seconds: 45)),
      );

      final recuperada = BrushingSession.fromMap(original.id, original.toMap());

      expect(recuperada.id, original.id);
      expect(recuperada.childId, 'nino-1');
      expect(recuperada.apoderadoUid, 'apoderado-1');
      expect(recuperada.fecha, inicio);
      expect(recuperada.momentoCapturaSegundos, 45);
      expect(recuperada.capturaSolicitadaEn, isNotNull);
      expect(recuperada.estadoEvidencia, EstadoEvidencia.pendiente);
    });
  });
}
