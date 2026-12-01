import 'package:cloud_firestore/cloud_firestore.dart';

class PerfilInfantil {
  const PerfilInfantil({
    required this.id,
    required this.apoderadoUid,
    required this.nombre,
    required this.apellido,
    required this.fechaNacimiento,
    required this.sexo,
  });

  final String id;
  final String apoderadoUid;
  final String nombre;
  final String apellido;
  final DateTime fechaNacimiento;
  final String sexo;

  String get nombreCompleto => '$nombre $apellido'.trim();

  int get edadActual => edadAl(DateTime.now());

  int edadAl(DateTime fecha) {
    var edad = fecha.year - fechaNacimiento.year;
    if (fecha.month < fechaNacimiento.month ||
        (fecha.month == fechaNacimiento.month &&
            fecha.day < fechaNacimiento.day)) {
      edad--;
    }
    return edad < 0 ? 0 : edad;
  }

  String get fechaNacimientoFormateada {
    final dia = fechaNacimiento.day.toString().padLeft(2, '0');
    final mes = fechaNacimiento.month.toString().padLeft(2, '0');
    return '$dia/$mes/${fechaNacimiento.year}';
  }

  PerfilInfantil copyWith({
    String? nombre,
    String? apellido,
    DateTime? fechaNacimiento,
    String? sexo,
  }) {
    return PerfilInfantil(
      id: id,
      apoderadoUid: apoderadoUid,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      sexo: sexo ?? this.sexo,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'apoderadoUid': apoderadoUid,
      'nombre': nombre.trim(),
      'apellido': apellido.trim(),
      'fechaNacimiento': _fechaIso(fechaNacimiento),
      'sexo': sexo,
    };
  }

  factory PerfilInfantil.fromMap(String id, Map<String, dynamic> map) {
    return PerfilInfantil(
      id: id,
      apoderadoUid: (map['apoderadoUid'] as String?) ?? '',
      nombre: (map['nombre'] as String?) ?? '',
      apellido: (map['apellido'] as String?) ?? '',
      fechaNacimiento: _leerFecha(map['fechaNacimiento']),
      sexo: (map['sexo'] as String?) ?? '',
    );
  }

  static String _fechaIso(DateTime fecha) {
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '${fecha.year}-$mes-$dia';
  }

  static DateTime _leerFecha(dynamic valor) {
    if (valor is Timestamp) return valor.toDate();

    final fecha = DateTime.tryParse(valor?.toString() ?? '');
    if (fecha == null) {
      throw const FormatException('La fecha de nacimiento no es válida.');
    }
    return fecha;
  }
}
