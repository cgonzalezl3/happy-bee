import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/models/brushing_session.dart';
import 'package:happy_bee/models/perfil_infantil.dart';
import 'package:happy_bee/services/brushing_service.dart';
import 'package:happy_bee/services/child_service.dart';

void main() {
  const uid = 'apoderado-1';
  final inicio = DateTime(2026, 11, 30, 20);
  late FakeFirebaseFirestore firestore;
  late DateTime ahora;
  late BrushingService servicio;

  final perfil = PerfilInfantil(
    id: 'nino-1',
    apoderadoUid: uid,
    nombre: 'Emilia',
    apellido: 'Ejemplo',
    fechaNacimiento: DateTime(2020),
    sexo: 'Femenino',
  );

  setUp(() {
    firestore = FakeFirebaseFirestore();
    ahora = inicio;
    servicio = BrushingService.forTesting(
      firestore: firestore,
      uid: uid,
      nowProvider: () => ahora,
    );
  });

  Future<BrushingSession> crear({bool permiso = true}) async {
    final sesion = await servicio.iniciar(
      perfil: perfil,
      permisoCamaraConcedido: permiso,
      sessionId: 'sesion-1',
      momentoCapturaSegundos: 50,
    );
    await firestore.collection('brushing_sessions').doc(sesion.id).update({
      'fecha': Timestamp.fromDate(inicio),
      'creadoEn': Timestamp.fromDate(inicio),
      'actualizadoEn': Timestamp.fromDate(inicio),
    });
    return sesion;
  }

  test('iniciar persiste la asociación y el momento aleatorio', () async {
    final sesion = await crear();

    expect(sesion.estado, EstadoSesion.enCurso);
    expect(sesion.momentoCapturaSegundos, 50);
    expect(sesion.estadoEvidencia, EstadoEvidencia.pendiente);

    final documento = await firestore
        .collection('brushing_sessions')
        .doc('sesion-1')
        .get();
    expect(documento.data()!['childId'], 'nino-1');
    expect(documento.data()!['apoderadoUid'], uid);
    expect(documento.data()!['duracionSegundos'], 0);
  });

  test('sin permiso registra el motivo sin impedir el inicio', () async {
    final sesion = await crear(permiso: false);

    expect(sesion.estadoEvidencia, EstadoEvidencia.noObtenida);
    expect(sesion.motivoEvidencia, MotivoEvidencia.permisoDenegado);
    expect(sesion.enCurso, isTrue);
  });

  test('reintentar con el mismo ID no duplica la sesión', () async {
    await crear();
    await servicio.iniciar(
      perfil: perfil,
      permisoCamaraConcedido: true,
      sessionId: 'sesion-1',
      momentoCapturaSegundos: 80,
    );

    final documentos = await firestore.collection('brushing_sessions').get();
    expect(documentos.docs, hasLength(1));
    expect(documentos.docs.single.data()['momentoCapturaSegundos'], 50);
  });

  test('sesionActivaPara recupera la sesión sin crear otra', () async {
    await crear();

    final recuperada = await servicio.sesionActivaPara('nino-1');

    expect(recuperada, isNotNull);
    expect(recuperada!.id, 'sesion-1');
    expect(recuperada.fecha, inicio);
  });

  test(
    'finalizar dos veces es idempotente y conserva una sola sesión',
    () async {
      final sesion = await crear();
      ahora = inicio.add(const Duration(seconds: 125));

      final primera = await servicio.finalizar(sesion);
      final segunda = await servicio.finalizar(primera);

      expect(primera.estado, EstadoSesion.finalizada);
      expect(segunda.estado, EstadoSesion.finalizada);
      expect(segunda.duracionSegundos, 125);
      expect(segunda.estadoEvidencia, EstadoEvidencia.noObtenida);
      expect(segunda.motivoEvidencia, MotivoEvidencia.omitida);

      final documentos = await firestore.collection('brushing_sessions').get();
      expect(documentos.docs, hasLength(1));
      expect(documentos.docs.single.data()['duracionSegundos'], 125);
    },
  );

  test(
    'registrar evidencia conserva archivo y metadatos al finalizar',
    () async {
      var sesion = await crear();
      sesion = await servicio.marcarCapturaSolicitada(sesion);
      sesion = await servicio.registrarEvidencia(
        sesion,
        evidenciaUrl: 'gs://bucket/evidencia.jpg',
        tamanoBytes: 1024,
      );
      ahora = inicio.add(const Duration(seconds: 120));

      final finalizada = await servicio.finalizar(sesion);

      expect(finalizada.tieneEvidencia, isTrue);
      expect(finalizada.evidenciaUrl, 'gs://bucket/evidencia.jpg');
      expect(finalizada.evidenciaContentType, 'image/jpeg');
      expect(finalizada.evidenciaTamanoBytes, 1024);
      expect(finalizada.motivoEvidencia, isNull);
    },
  );

  test('otro apoderado no puede obtener la sesión', () async {
    final sesion = await crear();
    final otroServicio = BrushingService.forTesting(
      firestore: firestore,
      uid: 'otro-apoderado',
    );

    expect(
      () => otroServicio.obtenerSesion(sesion.id),
      throwsA(isA<AccesoNoAutorizadoException>()),
    );
  });
}
