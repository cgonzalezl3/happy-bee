class ApoderadoResumen {
  const ApoderadoResumen({
    required this.uid,
    required this.nombre,
    required this.apellido,
    required this.correo,
  });

  final String uid;
  final String nombre;
  final String apellido;
  final String correo;

  String get nombreCompleto => '$nombre $apellido'.trim();

  factory ApoderadoResumen.fromMap(Map<String, dynamic> map) {
    return ApoderadoResumen(
      uid: (map['uid'] as String?) ?? '',
      nombre: (map['nombre'] as String?) ?? '',
      apellido: (map['apellido'] as String?) ?? '',
      correo: (map['correo'] as String?) ?? '',
    );
  }
}
