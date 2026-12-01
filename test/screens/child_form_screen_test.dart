import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/models/perfil_infantil.dart';
import 'package:happy_bee/screens/child_form_screen.dart';
import 'package:happy_bee/theme/app_theme.dart';

void main() {
  testWidgets('el formulario de edición carga los datos del perfil', (
    tester,
  ) async {
    final perfil = PerfilInfantil(
      id: 'perfil-1',
      apoderadoUid: 'apoderado-1',
      nombre: 'Emilia',
      apellido: 'Ejemplo',
      fechaNacimiento: DateTime(2020, 2, 1),
      sexo: 'Femenino',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ChildFormScreen(perfil: perfil),
      ),
    );

    expect(find.text('Emilia'), findsOneWidget);
    expect(find.text('Ejemplo'), findsOneWidget);
    expect(find.text('01/02/2020'), findsOneWidget);
    expect(find.text('Femenino'), findsOneWidget);
    expect(find.text('Guardar cambios'), findsOneWidget);
  });
}
