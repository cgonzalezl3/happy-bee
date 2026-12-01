import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/utils/capture_random.dart';

void main() {
  test('el momento aleatorio permanece entre 30 y 100 inclusive', () {
    final random = Random(7);

    for (var i = 0; i < 500; i++) {
      final segundo = generarMomentoCaptura(random: random);
      expect(segundo, greaterThanOrEqualTo(30));
      expect(segundo, lessThanOrEqualTo(100));
    }
  });
}
