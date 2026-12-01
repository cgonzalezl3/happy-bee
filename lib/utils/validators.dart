class AppValidators {
  static String? requerido(String? value, {String campo = 'Este campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$campo es obligatorio';
    }
    return null;
  }

  static String? correo(String? value) {
    final obligatorio = requerido(value, campo: 'El correo');
    if (obligatorio != null) return obligatorio;

    final correo = value!.trim();

    if (!correo.contains('@') || !correo.contains('.')) {
      return 'El correo debe contener "@" y "."';
    }

    if (correo.contains(' ')) {
      return 'El correo no debe contener espacios';
    }

    final partes = correo.split('@');
    if (partes.length != 2 || partes[0].isEmpty || partes[1].isEmpty) {
      return 'Ingresa un correo válido';
    }

    final dominio = partes[1];
    if (!dominio.contains('.') ||
        dominio.startsWith('.') ||
        dominio.endsWith('.')) {
      return 'Ingresa un dominio de correo válido';
    }

    return null;
  }

  static String? contrasena(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La contraseña es obligatoria';
    }

    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }

    return null;
  }

  static String? confirmarContrasena(String? value, String contrasena) {
    if (value == null || value.trim().isEmpty) {
      return 'La confirmación de contraseña es obligatoria';
    }

    if (value != contrasena) {
      return 'Las contraseñas no coinciden';
    }

    return null;
  }
}
