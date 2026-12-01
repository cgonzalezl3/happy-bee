enum RolUsuario {
  apoderado('apoderado', 'Apoderado');

  const RolUsuario(this.valor, this.etiqueta);

  final String valor;
  final String etiqueta;

  static RolUsuario fromValor(String? valor) {
    if (valor == apoderado.valor) return apoderado;
    throw FormatException('Rol de usuario no permitido: $valor');
  }
}

class Usuario {
  const Usuario({
    required this.uid,
    required this.nombre,
    required this.apellido,
    required this.correo,
    this.rut = '',
    this.telefono = '',
    this.rol = RolUsuario.apoderado,
  });

  final String uid;
  final RolUsuario rol;
  final String nombre;
  final String apellido;
  final String correo;
  final String rut;
  final String telefono;

  String get nombreCompleto => '$nombre $apellido'.trim();

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'rol': rol.valor,
      'nombre': nombre.trim(),
      'apellido': apellido.trim(),
      'correo': correo.trim().toLowerCase(),
      'rut': rut.trim(),
      'telefono': telefono.trim(),
    };
  }

  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      uid: (map['uid'] as String?) ?? '',
      rol: RolUsuario.fromValor(map['rol'] as String?),
      nombre: (map['nombre'] as String?) ?? '',
      apellido: (map['apellido'] as String?) ?? '',
      correo: (map['correo'] as String?) ?? '',
      rut: (map['rut'] as String?) ?? '',
      telefono: (map['telefono'] as String?) ?? '',
    );
  }
}
