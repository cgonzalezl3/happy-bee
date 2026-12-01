import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/models/brushing_stage.dart';

void main() {
  test('la guía tiene seis etapas que suman 120 segundos', () {
    expect(BrushingStage.etapas, hasLength(6));
    expect(
      BrushingStage.etapas.length * BrushingStage.duracionSegundos,
      BrushingStage.duracionTotalSegundos,
    );
    expect(BrushingStage.duracionTotalSegundos, 120);
  });

  test('todas las etapas enseñan una zona y el movimiento de barrido', () {
    for (final etapa in BrushingStage.etapas) {
      expect(etapa.zona.trim(), isNotEmpty);
      expect(etapa.instruccion.toLowerCase(), contains('barrido'));
    }
  });
}
