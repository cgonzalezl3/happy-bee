import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/models/perfil_infantil.dart';

void main() {
  group('PerfilInfantil', () {
    final perfil = PerfilInfantil(
      id: 'perfil-1',
      apoderadoUid: 'apoderado-1',
      nombre: '  Emilia ',
      apellido: ' Ejemplo ',
      fechaNacimiento: DateTime(2020, 11, 30),
      sexo: 'Femenino',
    );

    test('calcula la edad el día del cumpleaños', () {
      expect(perfil.edadAl(DateTime(2026, 11, 29)), 5);
      expect(perfil.edadAl(DateTime(2026, 11, 30)), 6);
    });

    test('no devuelve una edad negativa para una fecha futura', () {
      expect(perfil.edadAl(DateTime(2019, 1, 1)), 0);
    });

    test('guarda solo la fecha y no duplica la edad', () {
      final map = perfil.toMap();

      expect(map['fechaNacimiento'], '2020-11-30');
      expect(map.containsKey('edad'), isFalse);
      expect(map['nombre'], 'Emilia');
      expect(map['apellido'], 'Ejemplo');
      expect(map['apoderadoUid'], 'apoderado-1');
    });

    test('recupera una fecha ISO y una fecha completa heredada', () {
      final desdeIso = PerfilInfantil.fromMap('perfil-1', perfil.toMap());
      final heredado = PerfilInfantil.fromMap('perfil-2', {
        ...perfil.toMap(),
        'fechaNacimiento': '2020-11-30T00:00:00.000',
      });

      expect(desdeIso.fechaNacimiento, DateTime(2020, 11, 30));
      expect(heredado.fechaNacimiento, DateTime(2020, 11, 30));
    });

    test('mantiene la propiedad al actualizar los datos editables', () {
      final actualizado = perfil.copyWith(nombre: 'Nuevo nombre');

      expect(actualizado.id, perfil.id);
      expect(actualizado.apoderadoUid, perfil.apoderadoUid);
      expect(actualizado.nombre, 'Nuevo nombre');
      expect(actualizado.fechaNacimiento, perfil.fechaNacimiento);
    });
  });
}
