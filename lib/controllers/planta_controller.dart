import 'package:flutter_application_1/models/planta.dart';
import 'package:flutter_application_1/data/operaciones.dart';

class PlantaController {
  static final PlantaController _instance = PlantaController._internal();
  factory PlantaController() => _instance;
  PlantaController._internal();

  /// Obtiene todas las plantas de un usuario específico.
  Future<List<Planta>> obtenerPlantasDelUsuario(int usuarioId) async {
    try {
      return await Operaciones.consultarPlantas(usuarioId);
    } catch (e) {
      throw Exception('Error al obtener las plantas: $e');
    }
  }

  /// Añade una nueva planta para un usuario específico.
  Future<void> anadirPlanta(Planta planta, int usuarioId) async {
    try {
      await Operaciones.insertarPlanta(planta, usuarioId);
    } catch (e) {
      throw Exception('Error al añadir planta: $e');
    }
  }

  /// Borra una planta dado su ID y usuario.
  Future<void> borrarPlanta(int id, int usuarioId) async {
    try {
      await Operaciones.eliminarPlanta(id, usuarioId);
    } catch (e) {
      throw Exception('Error al borrar planta: $e');
    }
  }

  /// Actualiza una planta existente para un usuario específico.
  Future<void> actualizarPlanta(Planta planta, int usuarioId) async {
    try {
      await Operaciones.actualizarPlanta(planta, usuarioId);
    } catch (e) {
      throw Exception('Error al actualizar planta: $e');
    }
  }
}
