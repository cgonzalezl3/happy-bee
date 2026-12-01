import 'dart:math';

int generarMomentoCaptura({Random? random}) {
  final generador = random ?? Random.secure();
  return 30 + generador.nextInt(71);
}
