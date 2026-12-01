import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/models/brushing_session.dart';
import 'package:happy_bee/screens/brushing_guide_screen.dart';
import 'package:happy_bee/theme/app_theme.dart';

void main() {
  testWidgets('la guía muestra etapa, tiempo, zona y movimiento de barrido', (
    tester,
  ) async {
    final ahora = DateTime(2026, 11, 30, 20, 0, 25);
    final sesion = BrushingSession(
      id: 'sesion-1',
      childId: 'nino-1',
      apoderadoUid: 'apoderado-1',
      fecha: ahora.subtract(const Duration(seconds: 25)),
      momentoCapturaSegundos: 50,
      estadoEvidencia: EstadoEvidencia.noObtenida,
      motivoEvidencia: MotivoEvidencia.permisoDenegado,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BrushingGuideScreen(sesion: sesion, reloj: () => ahora),
      ),
    );

    expect(find.text('Etapa 2 de 6'), findsOneWidget);
    expect(find.text('01:35'), findsOneWidget);
    expect(find.text('Zona superior izquierda'), findsOneWidget);
    expect(find.text('Movimiento de barrido'), findsOneWidget);
    expect(
      find.textContaining('permiso de cámara no concedido'),
      findsOneWidget,
    );
    expect(find.text('Completa la guía para finalizar'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('al completar 120 segundos habilita finalizar y guardar', (
    tester,
  ) async {
    final ahora = DateTime(2026, 11, 30, 20, 2);
    final sesion = BrushingSession(
      id: 'sesion-1',
      childId: 'nino-1',
      apoderadoUid: 'apoderado-1',
      fecha: ahora.subtract(const Duration(seconds: 120)),
      momentoCapturaSegundos: 50,
      estadoEvidencia: EstadoEvidencia.noObtenida,
      motivoEvidencia: MotivoEvidencia.omitida,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BrushingGuideScreen(sesion: sesion, reloj: () => ahora),
      ),
    );

    expect(find.text('¡Guía completada!'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('Finalizar y guardar'), findsOneWidget);
    final boton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Finalizar y guardar'),
    );
    expect(boton.onPressed, isNotNull);

    await tester.pumpWidget(const SizedBox());
  });
}
