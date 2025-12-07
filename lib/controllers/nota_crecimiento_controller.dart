import 'package:flutter_application_1/models/nota_crecimiento.dart';
import 'package:flutter_application_1/data/operaciones.dart';

class NotaCrecimientoController {
  static final NotaCrecimientoController _instance = NotaCrecimientoController._internal();
  factory NotaCrecimientoController() => _instance;
  NotaCrecimientoController._internal();

  /// Inserta una nueva nota de crecimiento
  Future<void> insertarNota(NotaCrecimiento nota) async {
    try {
      await Operaciones.insertarNotaCrecimiento(nota);
    } catch (e) {
      throw Exception('Error al insertar nota de crecimiento: $e');
    }
  }

  /// Obtiene todas las notas de crecimiento de una planta específica
  Future<List<NotaCrecimiento>> obtenerNotasPorPlanta(int plantaId) async {
    try {
      return await Operaciones.obtenerNotasCrecimientoPorPlanta(plantaId);
    } catch (e) {
      throw Exception('Error al obtener notas de crecimiento: $e');
    }
  }

  /// Obtiene todas las notas de crecimiento
  Future<List<NotaCrecimiento>> obtenerTodasLasNotas() async {
    try {
      return await Operaciones.obtenerTodasNotasCrecimiento();
    } catch (e) {
      throw Exception('Error al obtener todas las notas: $e');
    }
  }

  /// Actualiza una nota de crecimiento existente
  Future<void> actualizarNota(NotaCrecimiento nota) async {
    try {
      await Operaciones.actualizarNotaCrecimiento(nota);
    } catch (e) {
      throw Exception('Error al actualizar nota: $e');
    }
  }

  /// Elimina una nota de crecimiento
  Future<void> eliminarNota(int id) async {
    try {
      await Operaciones.eliminarNotaCrecimiento(id);
    } catch (e) {
      throw Exception('Error al eliminar nota: $e');
    }
  }
}
