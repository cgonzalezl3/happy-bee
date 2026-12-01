import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/usuario.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Completer<void>? _registroPendiente;

  Stream<User?> get cambiosAutenticacion => _auth.authStateChanges();

  Future<Usuario> registrar({
    required String nombre,
    required String apellido,
    required String correo,
    required String contrasena,
    required String rut,
    required String telefono,
  }) async {
    final registro = Completer<void>();
    _registroPendiente = registro;
    UserCredential? credencial;

    try {
      credencial = await _auth.createUserWithEmailAndPassword(
        email: correo.trim().toLowerCase(),
        password: contrasena,
      );

      final user = credencial.user;
      if (user == null) {
        throw const RegistroIncompletoException();
      }

      final usuario = Usuario(
        uid: user.uid,
        nombre: nombre,
        apellido: apellido,
        correo: correo,
        rut: rut,
        telefono: telefono,
      );

      await _firestore.collection('usuarios').doc(user.uid).set({
        ...usuario.toMap(),
        'creadoEn': FieldValue.serverTimestamp(),
      });

      try {
        await user.updateDisplayName(usuario.nombreCompleto);
      } catch (_) {
        // El nombre visible de Auth no reemplaza al perfil de Firestore.
      }

      return usuario;
    } catch (_) {
      final user = credencial?.user;
      if (user != null) {
        var cuentaEliminada = true;
        try {
          await user.delete();
        } catch (_) {
          cuentaEliminada = false;
        }

        try {
          await _auth.signOut();
        } catch (_) {
          // Se conserva el error original del registro.
        }

        if (!cuentaEliminada) {
          throw const RegistroIncompletoException();
        }
      }
      rethrow;
    } finally {
      if (!registro.isCompleted) registro.complete();
      if (identical(_registroPendiente, registro)) {
        _registroPendiente = null;
      }
    }
  }

  Future<Usuario> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    try {
      final credencial = await _auth.signInWithEmailAndPassword(
        email: correo.trim().toLowerCase(),
        password: contrasena,
      );

      final user = credencial.user;
      if (user == null) throw const PerfilNoEncontradoException();
      return await _obtenerPerfil(user.uid);
    } catch (_) {
      try {
        await _auth.signOut();
      } catch (_) {
        // La interfaz no debe informar un error con una sesión parcial activa.
      }
      rethrow;
    }
  }

  Future<Usuario?> obtenerSesionActual() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      return await _obtenerPerfil(user.uid);
    } on PerfilNoEncontradoException {
      await _auth.signOut();
      return null;
    } on RolNoPermitidoException {
      await _auth.signOut();
      return null;
    } on FormatException {
      await _auth.signOut();
      return null;
    }
  }

  Future<Usuario> _obtenerPerfil(String uid) async {
    final registro = _registroPendiente;
    if (registro != null && !registro.isCompleted) {
      await registro.future;
    }

    final documento = await _firestore.collection('usuarios').doc(uid).get();
    final data = documento.data();

    if (!documento.exists || data == null) {
      throw const PerfilNoEncontradoException();
    }
    if (data['rol'] != RolUsuario.apoderado.valor) {
      throw const RolNoPermitidoException();
    }

    return Usuario.fromMap({...data, 'uid': uid});
  }

  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }
}

class PerfilNoEncontradoException implements Exception {
  const PerfilNoEncontradoException();

  @override
  String toString() => 'No se encontró el perfil del apoderado.';
}

class RolNoPermitidoException implements Exception {
  const RolNoPermitidoException();

  @override
  String toString() => 'HappyBee solo permite iniciar sesión como apoderado.';
}

class RegistroIncompletoException implements Exception {
  const RegistroIncompletoException();

  @override
  String toString() =>
      'La cuenta no pudo prepararse completamente y requiere revisión.';
}
