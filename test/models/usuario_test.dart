import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/models/usuario.dart';

void main() {
  group('Usuario', () {
    test('normaliza los datos antes de guardarlos', () {
      const usuario = Usuario(
        uid: 'uid-1',
        nombre: '  Ana  ',
        apellido: '  Pérez  ',
        correo: 'ANA@CORREO.COM ',
        rut: ' 11.111.111-1 ',
        telefono: ' +56 9 1111 1111 ',
      );

      expect(usuario.toMap(), {
        'uid': 'uid-1',
        'rol': 'apoderado',
        'nombre': 'Ana',
        'apellido': 'Pérez',
        'correo': 'ana@correo.com',
        'rut': '11.111.111-1',
        'telefono': '+56 9 1111 1111',
      });
    });

    test('rechaza un rol ausente en vez de asumir apoderado', () {
      expect(
        () => Usuario.fromMap({'uid': 'uid-1'}),
        throwsA(isA<FormatException>()),
      );
    });

    test('rechaza los roles fuera del alcance', () {
      for (final rol in ['nino', 'dentista', 'administrador']) {
        expect(
          () => RolUsuario.fromValor(rol),
          throwsA(isA<FormatException>()),
        );
      }
    });
  });
}
