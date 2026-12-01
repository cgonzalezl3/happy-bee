import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/widgets/app_logo.dart';

void main() {
  testWidgets('el logo compacto se utiliza en las pantallas generales', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(textDirection: TextDirection.ltr, child: AppLogo()),
    );

    final imagen = tester.widget<Image>(find.byType(Image));
    expect(
      (imagen.image as AssetImage).assetName,
      'assets/brand/logo/happ_bee_logo.png',
    );
  });

  testWidgets('el segundo logo se utiliza en bienvenida', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: AppLogo.welcome(),
      ),
    );

    final imagen = tester.widget<Image>(find.byType(Image));
    expect(
      (imagen.image as AssetImage).assetName,
      'assets/brand/logo/happy_bee_logo2.png',
    );
  });
}
