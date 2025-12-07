class ValidacionService {
  static final ValidacionService _instance = ValidacionService._internal();
  factory ValidacionService() => _instance;
  ValidacionService._internal();

  /// Valida si el usuario es válido
  String? validarUsuario(String? usuario) {
    if (usuario == null || usuario.isEmpty) {
      return 'El nombre de usuario es requerido';
    }
    if (usuario.length < 3) {
      return 'El usuario debe tener al menos 3 caracteres';
    }
    if (usuario.length > 20) {
      return 'El usuario no puede tener más de 20 caracteres';
    }
    // Solo letras, números y guión bajo
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(usuario)) {
      return 'El usuario solo puede contener letras, números y guión bajo';
    }
    return null;
  }

  /// Valida si la contraseña es válida
  String? validarContrasena(String? contrasena) {
    if (contrasena == null || contrasena.isEmpty) {
      return 'La contraseña es requerida';
    }
    if (contrasena.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    if (contrasena.length > 50) {
      return 'La contraseña no puede tener más de 50 caracteres';
    }
    return null;
  }

  /// Valida si el nombre de la planta es válido
  String? validarNombrePlanta(String? nombre) {
    if (nombre == null || nombre.isEmpty) {
      return 'El nombre de la planta es requerido';
    }
    if (nombre.length < 2) {
      return 'El nombre debe tener al menos 2 caracteres';
    }
    if (nombre.length > 50) {
      return 'El nombre no puede tener más de 50 caracteres';
    }
    return null;
  }

  /// Valida si el tipo de planta es válido
  String? validarTipoPlanta(String? tipo) {
    if (tipo == null || tipo.isEmpty) {
      return 'El tipo de planta es requerido';
    }
    if (tipo.length > 30) {
      return 'El tipo no puede tener más de 30 caracteres';
    }
    return null;
  }

  /// Valida si el clima es válido
  String? validarClima(String? clima) {
    if (clima == null || clima.isEmpty) {
      return 'El clima es requerido';
    }
    if (clima.length > 30) {
      return 'El clima no puede tener más de 30 caracteres';
    }
    return null;
  }

  /// Valida si la descripción es válida
  String? validarDescripcion(String? descripcion) {
    if (descripcion == null || descripcion.isEmpty) {
      return 'La descripción es requerida';
    }
    if (descripcion.length < 10) {
      return 'La descripción debe tener al menos 10 caracteres';
    }
    if (descripcion.length > 500) {
      return 'La descripción no puede tener más de 500 caracteres';
    }
    return null;
  }

  /// Valida si el texto de una nota es válido
  String? validarTextoNota(String? texto) {
    if (texto == null || texto.isEmpty) {
      return 'El texto de la nota es requerido';
    }
    if (texto.length < 5) {
      return 'La nota debe tener al menos 5 caracteres';
    }
    if (texto.length > 1000) {
      return 'La nota no puede tener más de 1000 caracteres';
    }
    return null;
  }

  /// Valida si todos los campos están completos
  bool todosLosCamposCompletos(List<String?> campos) {
    return campos.every((campo) => campo != null && campo.isNotEmpty);
  }
}
