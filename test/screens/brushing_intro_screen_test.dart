import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/models/perfil_infantil.dart';
import 'package:happy_bee/screens/brushing_guide_screen.dart';
import 'package:happy_bee/screens/brushing_intro_screen.dart';
import 'package:happy_bee/services/brushing_service.dart';
import 'package:happy_bee/services/camera_access_service.dart';
import 'package:happy_bee/theme/app_theme.dart';

class _PermisoDenegado extends CameraAccessService {
  const _PermisoDenegado();

  @override
  Future<ResultadoPermisoCamara> solicitarPermiso() async {
    return ResultadoPermisoCamara.denegado;
  }
}

void main() {
  testWidgets('explica la evidencia antes de continuar sin permiso', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final servicio = BrushingService.forTesting(
      firestore: firestore,
      uid: 'apoderado-1',
    );
    final perfil = PerfilInfantil(
      id: 'nino-1',
      apoderadoUid: 'apoderado-1',
      nombre: 'Emilia',
      apellido: 'Ejemplo',
      fechaNacimiento: DateTime(2020),
      sexo: 'Femenino',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BrushingIntroScreen(
          perfil: perfil,
          brushingService: servicio,
          cameraAccessService: const _PermisoDenegado(),
        ),
      ),
    );

    expect(find.textContaining('punto aleatorio'), findsOneWidget);
    expect(find.textContaining('No se tomarán fotos ocultas'), findsOneWidget);
    expect(find.textContaining('se guardará sin evidencia'), findsOneWidget);

    await tester.ensureVisible(find.text('Entiendo y continuar'));
    await tester.tap(find.text('Entiendo y continuar'));
    await tester.pumpAndSettle();

    expect(find.byType(BrushingGuideScreen), findsOneWidget);
    final documentos = await firestore.collection('brushing_sessions').get();
    expect(documentos.docs, hasLength(1));
    expect(
      documentos.docs.single.data()['motivoEvidencia'],
      'permiso_denegado',
    );

    await tester.pumpWidget(const SizedBox());
  });
}
