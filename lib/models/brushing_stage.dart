class BrushingStage {
  const BrushingStage({
    required this.titulo,
    required this.zona,
    required this.instruccion,
    required this.indiceZona,
  });

  final String titulo;
  final String zona;
  final String instruccion;
  final int indiceZona;

  static const duracionSegundos = 20;
  static const duracionTotalSegundos = 120;

  static const etapas = [
    BrushingStage(
      titulo: 'Comenzamos arriba',
      zona: 'Zona superior derecha',
      instruccion:
          'Apoya suavemente el cepillo y realiza movimientos de barrido hacia afuera.',
      indiceZona: 0,
    ),
    BrushingStage(
      titulo: 'Cambiamos de lado',
      zona: 'Zona superior izquierda',
      instruccion:
          'Continúa con movimientos de barrido, cubriendo los dientes de esta zona.',
      indiceZona: 1,
    ),
    BrushingStage(
      titulo: 'Ahora abajo',
      zona: 'Zona inferior derecha',
      instruccion:
          'Guía el cepillo con movimientos de barrido y llega suavemente a cada diente.',
      indiceZona: 2,
    ),
    BrushingStage(
      titulo: 'Último cuadrante',
      zona: 'Zona inferior izquierda',
      instruccion:
          'Mantén el barrido y cambia la orientación para limpiar las caras internas.',
      indiceZona: 3,
    ),
    BrushingStage(
      titulo: 'Superficies de masticación',
      zona: 'Parte superior de los dientes',
      instruccion:
          'Cepilla las superficies que usas para masticar con barridos cortos hacia adelante y atrás.',
      indiceZona: 4,
    ),
    BrushingStage(
      titulo: 'Repaso final',
      zona: 'Caras externas e internas',
      instruccion:
          'Revisa cada zona y repite el movimiento de barrido sin presionar con fuerza.',
      indiceZona: 5,
    ),
  ];
}
