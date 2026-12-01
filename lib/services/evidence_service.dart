import 'dart:io';

import 'package:camera/camera.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/brushing_session.dart';
import 'brushing_service.dart';

class EvidenceService {
  EvidenceService._({FirebaseStorage? storage, BrushingService? brushing})
    : _storage = storage ?? FirebaseStorage.instance,
      _brushing = brushing ?? BrushingService.instance;

  static final EvidenceService instance = EvidenceService._();

  factory EvidenceService.forTesting({
    required FirebaseStorage storage,
    required BrushingService brushing,
  }) {
    return EvidenceService._(storage: storage, brushing: brushing);
  }

  static const maximoBytes = 5 * 1024 * 1024;

  final FirebaseStorage _storage;
  final BrushingService _brushing;

  static String rutaPara(BrushingSession sesion) {
    return 'evidencias_cepillado/${sesion.apoderadoUid}/'
        '${sesion.childId}/${sesion.id}.jpg';
  }

  Future<BrushingSession> subirEvidencia(
    BrushingSession sesion,
    XFile fotografia,
  ) async {
    final actual = await _brushing.obtenerSesion(sesion.id);
    if (!actual.puedeCapturar) {
      throw const BrushingSessionException(
        'La sesión no admite captura de evidencia.',
      );
    }

    final archivo = File(fotografia.path);
    final tamano = await archivo.length();
    if (tamano <= 0 || tamano > maximoBytes) {
      throw const BrushingSessionException(
        'La fotografía debe ocupar entre 1 byte y 5 MiB.',
      );
    }

    final ruta = rutaPara(actual);
    final referencia = _storage.ref(ruta);
    await referencia.putFile(
      archivo,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return _brushing.registrarEvidencia(
      actual,
      evidenciaUrl: 'gs://${referencia.bucket}/$ruta',
      tamanoBytes: tamano,
    );
  }
}
