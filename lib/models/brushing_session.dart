import 'package:cloud_firestore/cloud_firestore.dart';

abstract final class EstadoSesion {
  static const enCurso = 'en_curso';
  static const finalizada = 'finalizada';
}

abstract final class EstadoEvidencia {
  static const pendiente = 'pendiente';
  static const obtenida = 'obtenida';
  static const noObtenida = 'no_obtenida';
}

abstract final class MotivoEvidencia {
  static const permisoDenegado = 'permiso_denegado';
  static const errorCamara = 'error_camara';
  static const errorSubida = 'error_subida';
  static const omitida = 'omitida';
}

class BrushingSession {
  const BrushingSession({
    required this.id,
    required this.childId,
    required this.apoderadoUid,
    required this.fecha,
    required this.momentoCapturaSegundos,
    required this.estadoEvidencia,
    this.finalizadaEn,
    this.duracionSegundos = 0,
    this.estado = EstadoSesion.enCurso,
    this.evidenciaUrl,
    this.motivoEvidencia,
    this.capturaSolicitadaEn,
    this.capturadaEn,
    this.evidenciaContentType,
    this.evidenciaTamanoBytes,
  });

  final String id;
  final String childId;
  final String apoderadoUid;
  final DateTime fecha;
  final DateTime? finalizadaEn;
  final int duracionSegundos;
  final String estado;
  final int momentoCapturaSegundos;
  final String? evidenciaUrl;
  final String estadoEvidencia;
  final String? motivoEvidencia;
  final DateTime? capturaSolicitadaEn;
  final DateTime? capturadaEn;
  final String? evidenciaContentType;
  final int? evidenciaTamanoBytes;

  bool get enCurso => estado == EstadoSesion.enCurso;
  bool get tieneEvidencia => estadoEvidencia == EstadoEvidencia.obtenida;
  bool get puedeCapturar =>
      enCurso && estadoEvidencia == EstadoEvidencia.pendiente;

  bool debePresentarCaptura(int segundosTranscurridos) {
    return puedeCapturar &&
        capturaSolicitadaEn == null &&
        segundosTranscurridos >= momentoCapturaSegundos &&
        segundosTranscurridos < 120;
  }

  BrushingSession copyWith({
    DateTime? finalizadaEn,
    int? duracionSegundos,
    String? estado,
    String? evidenciaUrl,
    String? estadoEvidencia,
    String? motivoEvidencia,
    DateTime? capturaSolicitadaEn,
    DateTime? capturadaEn,
    String? evidenciaContentType,
    int? evidenciaTamanoBytes,
  }) {
    return BrushingSession(
      id: id,
      childId: childId,
      apoderadoUid: apoderadoUid,
      fecha: fecha,
      finalizadaEn: finalizadaEn ?? this.finalizadaEn,
      duracionSegundos: duracionSegundos ?? this.duracionSegundos,
      estado: estado ?? this.estado,
      momentoCapturaSegundos: momentoCapturaSegundos,
      evidenciaUrl: evidenciaUrl ?? this.evidenciaUrl,
      estadoEvidencia: estadoEvidencia ?? this.estadoEvidencia,
      motivoEvidencia: motivoEvidencia ?? this.motivoEvidencia,
      capturaSolicitadaEn: capturaSolicitadaEn ?? this.capturaSolicitadaEn,
      capturadaEn: capturadaEn ?? this.capturadaEn,
      evidenciaContentType: evidenciaContentType ?? this.evidenciaContentType,
      evidenciaTamanoBytes: evidenciaTamanoBytes ?? this.evidenciaTamanoBytes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'childId': childId,
      'apoderadoUid': apoderadoUid,
      'fecha': Timestamp.fromDate(fecha),
      'finalizadaEn': finalizadaEn == null
          ? null
          : Timestamp.fromDate(finalizadaEn!),
      'duracionSegundos': duracionSegundos,
      'estado': estado,
      'momentoCapturaSegundos': momentoCapturaSegundos,
      'evidenciaUrl': evidenciaUrl,
      'estadoEvidencia': estadoEvidencia,
      'motivoEvidencia': motivoEvidencia,
      'capturaSolicitadaEn': capturaSolicitadaEn == null
          ? null
          : Timestamp.fromDate(capturaSolicitadaEn!),
      'capturadaEn': capturadaEn == null
          ? null
          : Timestamp.fromDate(capturadaEn!),
      'evidenciaContentType': evidenciaContentType,
      'evidenciaTamanoBytes': evidenciaTamanoBytes,
    };
  }

  factory BrushingSession.fromMap(String id, Map<String, dynamic> map) {
    final fecha = _leerFecha(map['fecha']);
    if (fecha == null) {
      throw const FormatException('La sesión no tiene una fecha válida.');
    }

    return BrushingSession(
      id: id,
      childId: (map['childId'] as String?) ?? '',
      apoderadoUid: (map['apoderadoUid'] as String?) ?? '',
      fecha: fecha,
      finalizadaEn: _leerFecha(map['finalizadaEn']),
      duracionSegundos: _leerEntero(map['duracionSegundos']),
      estado: (map['estado'] as String?) ?? '',
      momentoCapturaSegundos: _leerEntero(map['momentoCapturaSegundos']),
      evidenciaUrl: map['evidenciaUrl'] as String?,
      estadoEvidencia: (map['estadoEvidencia'] as String?) ?? '',
      motivoEvidencia: map['motivoEvidencia'] as String?,
      capturaSolicitadaEn: _leerFecha(map['capturaSolicitadaEn']),
      capturadaEn: _leerFecha(map['capturadaEn']),
      evidenciaContentType: map['evidenciaContentType'] as String?,
      evidenciaTamanoBytes: map['evidenciaTamanoBytes'] == null
          ? null
          : _leerEntero(map['evidenciaTamanoBytes']),
    );
  }

  static DateTime? _leerFecha(dynamic valor) {
    if (valor == null) return null;
    if (valor is Timestamp) return valor.toDate();
    if (valor is DateTime) return valor;
    return DateTime.tryParse(valor.toString());
  }

  static int _leerEntero(dynamic valor) {
    if (valor is num) return valor.toInt();
    return int.tryParse(valor?.toString() ?? '') ?? 0;
  }
}
