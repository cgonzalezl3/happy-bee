import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/perfil_infantil.dart';

class ChildService {
  ChildService._();

  static final ChildService instance = ChildService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _perfiles =>
      _firestore.collection('perfiles_infantiles');

  String get _apoderadoUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const SesionNoDisponibleException();
    return uid;
  }

  Stream<List<PerfilInfantil>> perfilesDelApoderadoActual() {
    return _perfiles
        .where('apoderadoUid', isEqualTo: _apoderadoUid)
        .snapshots()
        .map((snapshot) {
          final perfiles = snapshot.docs
              .map((doc) => PerfilInfantil.fromMap(doc.id, doc.data()))
              .toList();
          perfiles.sort(
            (a, b) => a.nombreCompleto.toLowerCase().compareTo(
              b.nombreCompleto.toLowerCase(),
            ),
          );
          return perfiles;
        });
  }

  Future<PerfilInfantil> crear({
    required String nombre,
    required String apellido,
    required DateTime fechaNacimiento,
    required String sexo,
  }) async {
    final documento = _perfiles.doc();
    final perfil = PerfilInfantil(
      id: documento.id,
      apoderadoUid: _apoderadoUid,
      nombre: nombre.trim(),
      apellido: apellido.trim(),
      fechaNacimiento: fechaNacimiento,
      sexo: sexo,
    );

    await documento.set({
      ...perfil.toMap(),
      'creadoEn': FieldValue.serverTimestamp(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
    return perfil;
  }

  Future<PerfilInfantil> actualizar(
    PerfilInfantil original, {
    required String nombre,
    required String apellido,
    required DateTime fechaNacimiento,
    required String sexo,
  }) async {
    if (original.apoderadoUid != _apoderadoUid) {
      throw const AccesoNoAutorizadoException();
    }

    final actualizado = original.copyWith(
      nombre: nombre.trim(),
      apellido: apellido.trim(),
      fechaNacimiento: fechaNacimiento,
      sexo: sexo,
    );

    await _perfiles.doc(original.id).update({
      ...actualizado.toMap(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
    return actualizado;
  }
}

class SesionNoDisponibleException implements Exception {
  const SesionNoDisponibleException();

  @override
  String toString() => 'No hay una sesión de apoderado activa.';
}

class AccesoNoAutorizadoException implements Exception {
  const AccesoNoAutorizadoException();

  @override
  String toString() => 'El perfil infantil pertenece a otro apoderado.';
}
