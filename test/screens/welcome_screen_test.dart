import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/screens/register_screen.dart';
import 'package:happy_bee/screens/welcome_screen.dart';
import 'package:happy_bee/theme/app_theme.dart';

void main() {
  testWidgets(
    'el registro público abre directamente el formulario de apoderado',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const WelcomeScreen()),
      );

      await tester.tap(find.text('Registrarse'));
      await tester.pumpAndSettle();

      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(find.text('Registro de apoderado'), findsOneWidget);
      expect(find.text('Niño / Alumno'), findsNothing);
      expect(find.text('Dentista'), findsNothing);
    },
  );
}
