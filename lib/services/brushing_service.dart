import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/brushing_session.dart';
import '../models/perfil_infantil.dart';
import '../utils/capture_random.dart';
import 'child_service.dart';

class BrushingService {
  BrushingService._({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    String Function()? uidProvider,
    DateTime Function()? nowProvider,
  }) : _auth = auth,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _uidProvider = uidProvider,
       _now = nowProvider ?? DateTime.now;

  static final BrushingService instance = BrushingService._(
    auth: FirebaseAuth.instance,
  );

  factory BrushingService.forTesting({
    required FirebaseFirestore firestore,
    required String uid,
    DateTime Function()? nowProvider,
  }) {
    return BrushingService._(
      firestore: firestore,
      uidProvider: () => uid,
      nowProvider: nowProvider,
    );
  }

  final FirebaseAuth? _auth;
  final FirebaseFirestore _firestore;
  final String Function()? _uidProvider;
  final DateTime Function() _now;

  CollectionReference<Map<String, dynamic>> get _sesiones =>
      _firestore.collection('brushing_sessions');

  String get _apoderadoUid {
    final uid = _uidProvider?.call() ?? _auth?.currentUser?.uid;
    if (uid == null) throw const SesionNoDisponibleException();
    return uid;
  }

  Future<BrushingSession?> sesionActivaPara(String childId) async {
    final snapshot = await _sesiones
        .where('apoderadoUid', isEqualTo: _apoderadoUid)
        .where('childId', isEqualTo: childId)
        .where('estado', isEqualTo: EstadoSesion.enCurso)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return BrushingSession.fromMap(
      snapshot.docs.first.id,
      snapshot.docs.first.data(),
    );
  }

  Future<BrushingSession> iniciar({
    required PerfilInfantil perfil,
    required bool permisoCamaraConcedido,
    String? sessionId,
    int? momentoCapturaSegundos,
  }) async {
    final uid = _apoderadoUid;
    if (perfil.apoderadoUid != uid) {
      throw const AccesoNoAutorizadoException();
    }

    final activa = await sesionActivaPara(perfil.id);
    if (activa != null) return activa;

    final documento = _sesiones.doc(sessionId);
    final existente = await documento.get();
    if (existente.exists) {
      final sesion = BrushingSession.fromMap(documento.id, existente.data()!);
      _validarPropiedad(sesion);
      if (!sesion.enCurso) {
        throw const BrushingSessionException('La sesión ya fue finalizada.');
      }
      return sesion;
    }

    final ahora = _now();
    final sesion = BrushingSession(
      id: documento.id,
      childId: perfil.id,
      apoderadoUid: uid,
      fecha: ahora,
      momentoCapturaSegundos: momentoCapturaSegundos ?? generarMomentoCaptura(),
      estadoEvidencia: permisoCamaraConcedido
          ? EstadoEvidencia.pendiente
          : EstadoEvidencia.noObtenida,
      motivoEvidencia: permisoCamaraConcedido
          ? null
          : MotivoEvidencia.permisoDenegado,
    );

    await documento.set({
      ...sesion.toMap(),
      'fecha': FieldValue.serverTimestamp(),
      'creadoEn': FieldValue.serverTimestamp(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
    return sesion;
  }

  Future<BrushingSession> obtenerSesion(String sessionId) async {
    final documento = await _sesiones.doc(sessionId).get();
    if (!documento.exists || documento.data() == null) {
      throw const BrushingSessionException('La sesión no existe.');
    }
    final sesion = BrushingSession.fromMap(documento.id, documento.data()!);
    _validarPropiedad(sesion);
    return sesion;
  }

  Future<BrushingSession> marcarCapturaSolicitada(
    BrushingSession sesion,
  ) async {
    _validarPropiedad(sesion);
    final documento = _sesiones.doc(sesion.id);

    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(documento);
      final actual = _desdeTransaccion(snapshot);
      if (!actual.enCurso) {
        throw const BrushingSessionException(
          'No se puede solicitar evidencia en una sesión finalizada.',
        );
      }
      if (actual.capturaSolicitadaEn != null) return actual;

      final ahora = _now();
      transaction.update(documento, {
        'capturaSolicitadaEn': FieldValue.serverTimestamp(),
        'actualizadoEn': FieldValue.serverTimestamp(),
      });
      return actual.copyWith(capturaSolicitadaEn: ahora);
    });
  }

  Future<BrushingSession> registrarEvidencia(
    BrushingSession sesion, {
    required String evidenciaUrl,
    required int tamanoBytes,
  }) async {
    _validarPropiedad(sesion);
    final documento = _sesiones.doc(sesion.id);

    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(documento);
      final actual = _desdeTransaccion(snapshot);
      if (!actual.enCurso) {
        throw const BrushingSessionException(
          'No se puede guardar evidencia en una sesión finalizada.',
        );
      }

      final ahora = _now();
      transaction.update(documento, {
        'evidenciaUrl': evidenciaUrl,
        'estadoEvidencia': EstadoEvidencia.obtenida,
        'motivoEvidencia': null,
        'capturadaEn': FieldValue.serverTimestamp(),
        'evidenciaContentType': 'image/jpeg',
        'evidenciaTamanoBytes': tamanoBytes,
        'actualizadoEn': FieldValue.serverTimestamp(),
      });
      return actual.copyWith(
        evidenciaUrl: evidenciaUrl,
        estadoEvidencia: EstadoEvidencia.obtenida,
        capturadaEn: ahora,
        evidenciaContentType: 'image/jpeg',
        evidenciaTamanoBytes: tamanoBytes,
      );
    });
  }

  Future<BrushingSession> marcarSinEvidencia(
    BrushingSession sesion,
    String motivo,
  ) async {
    _validarPropiedad(sesion);
    final documento = _sesiones.doc(sesion.id);

    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(documento);
      final actual = _desdeTransaccion(snapshot);
      if (!actual.enCurso || actual.tieneEvidencia) return actual;

      transaction.update(documento, {
        'estadoEvidencia': EstadoEvidencia.noObtenida,
        'motivoEvidencia': motivo,
        'actualizadoEn': FieldValue.serverTimestamp(),
      });
      return actual.copyWith(
        estadoEvidencia: EstadoEvidencia.noObtenida,
        motivoEvidencia: motivo,
      );
    });
  }

  Future<BrushingSession> finalizar(BrushingSession sesion) async {
    _validarPropiedad(sesion);
    final documento = _sesiones.doc(sesion.id);

    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(documento);
      final actual = _desdeTransaccion(snapshot);
      if (!actual.enCurso) return actual;

      final ahora = _now();
      var duracion = ahora.difference(actual.fecha).inSeconds;
      if (duracion < 0) duracion = 0;
      final sinEvidenciaPendiente =
          actual.estadoEvidencia == EstadoEvidencia.pendiente;

      transaction.update(documento, {
        'finalizadaEn': FieldValue.serverTimestamp(),
        'duracionSegundos': duracion,
        'estado': EstadoSesion.finalizada,
        if (sinEvidenciaPendiente) ...{
          'estadoEvidencia': EstadoEvidencia.noObtenida,
          'motivoEvidencia': MotivoEvidencia.omitida,
        },
        'actualizadoEn': FieldValue.serverTimestamp(),
      });

      return actual.copyWith(
        finalizadaEn: ahora,
        duracionSegundos: duracion,
        estado: EstadoSesion.finalizada,
        estadoEvidencia: sinEvidenciaPendiente
            ? EstadoEvidencia.noObtenida
            : actual.estadoEvidencia,
        motivoEvidencia: sinEvidenciaPendiente
            ? MotivoEvidencia.omitida
            : actual.motivoEvidencia,
      );
    });
  }

  BrushingSession _desdeTransaccion(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    if (!snapshot.exists || snapshot.data() == null) {
      throw const BrushingSessionException('La sesión no existe.');
    }
    final sesion = BrushingSession.fromMap(snapshot.id, snapshot.data()!);
    _validarPropiedad(sesion);
    return sesion;
  }

  void _validarPropiedad(BrushingSession sesion) {
    if (sesion.apoderadoUid != _apoderadoUid) {
      throw const AccesoNoAutorizadoException();
    }
  }
}

class BrushingSessionException implements Exception {
  const BrushingSessionException(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}
