import 'package:flutter_application_1/models/note.dart';
import 'package:flutter_application_1/data/operaciones.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class UsuarioController {
  static final UsuarioController _instance = UsuarioController._internal();
  factory UsuarioController() => _instance;
  UsuarioController._internal();

  Note? _usuarioActual;
  Note? get usuarioActual => _usuarioActual;

  /// Inicializa el controlador y carga la sesión guardada
  Future<void> inicializar() async {
    await _cargarSesionGuardada();
  }

  /// Guarda la sesión del usuario en SharedPreferences
  Future<void> _guardarSesion(Note usuario) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usuarioJson = jsonEncode({
        'id': usuario.id,
        'usuario': usuario.usuario,
        'contrasena': usuario.contrasena,
        'imagen': usuario.imagen,
        'correo': usuario.correo,
      });
      await prefs.setString('usuario_sesion', usuarioJson);
    } catch (e) {
      // ignore: avoid_print
      print('Error al guardar sesión: $e');
    }
  }

  /// Carga la sesión guardada desde SharedPreferences
  Future<void> _cargarSesionGuardada() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usuarioJson = prefs.getString('usuario_sesion');

      if (usuarioJson != null) {
        final usuarioData = jsonDecode(usuarioJson);
        _usuarioActual = Note(
          id: usuarioData['id'],
          usuario: usuarioData['usuario'],
          contrasena: usuarioData['contrasena'],
          imagen: usuarioData['imagen'],
          correo: usuarioData['correo'],
        );
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error al cargar sesión: $e');
      _usuarioActual = null;
    }
  }

  /// Limpia la sesión guardada
  Future<void> _limpiarSesionGuardada() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('usuario_sesion');
    } catch (e) {
      // ignore: avoid_print
      print('Error al limpiar sesión: $e');
    }
  }

  /// Autentica un usuario con las credenciales proporcionadas
  Future<Note?> autenticar(String usuario, String contrasena) async {
    try {
      final usuarios = await Operaciones.consulta();
      final encontrados = usuarios
          .where((u) => u.usuario == usuario && u.contrasena == contrasena)
          .toList();

      if (encontrados.isNotEmpty) {
        _usuarioActual = encontrados.first;
        await _guardarSesion(_usuarioActual!);
        return _usuarioActual;
      }
      return null;
    } catch (e) {
      throw Exception('Error al autenticar usuario: $e');
    }
  }

  /// Busca un usuario por nombre de usuario
  Future<Note?> buscarUsuario(String usuario) async {
    try {
      final usuarios = await Operaciones.consulta();
      final encontrados = usuarios.where((u) => u.usuario == usuario).toList();
      return encontrados.isNotEmpty ? encontrados.first : null;
    } catch (e) {
      throw Exception('Error al buscar usuario: $e');
    }
  }

  /// Registra un nuevo usuario
  Future<bool> registrarUsuario(Note usuario) async {
    try {
      // Verificar si el usuario ya existe
      final usuarioExistente = await buscarUsuario(usuario.usuario);
      if (usuarioExistente != null) {
        throw Exception('El usuario ya existe');
      }

      await Operaciones.insertar(usuario);
      return true;
    } catch (e) {
      throw Exception('Error al registrar usuario: $e');
    }
  }

  /// Actualiza los datos del usuario
  Future<bool> actualizarUsuario(Note usuario) async {
    try {
      await Operaciones.actualizar(usuario);
      if (_usuarioActual?.id == usuario.id) {
        _usuarioActual = usuario;
        await _guardarSesion(_usuarioActual!);
      }
      return true;
    } catch (e) {
      throw Exception('Error al actualizar usuario: $e');
    }
  }

  /// Obtiene todos los usuarios
  Future<List<Note>> obtenerTodosLosUsuarios() async {
    try {
      return await Operaciones.consulta();
    } catch (e) {
      throw Exception('Error al obtener usuarios: $e');
    }
  }

  /// Elimina un usuario
  Future<bool> eliminarUsuario(Note usuario) async {
    try {
      await Operaciones.eliminar(usuario);
      if (_usuarioActual?.id == usuario.id) {
        _usuarioActual = null;
        await _limpiarSesionGuardada();
      }
      return true;
    } catch (e) {
      throw Exception('Error al eliminar usuario: $e');
    }
  }

  /// Cierra la sesión del usuario actual
  Future<void> cerrarSesion() async {
    _usuarioActual = null;
    await _limpiarSesionGuardada();
  }

  /// Verifica si hay un usuario logueado
  bool estaLogueado() {
    return _usuarioActual != null;
  }
}
