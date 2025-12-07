import 'package:flutter_application_1/data/operaciones.dart';
import 'package:flutter_application_1/models/configuracion_notificacion.dart';

class NotificacionController {
  static final NotificacionController _instance = NotificacionController._internal();
  factory NotificacionController() => _instance;
  NotificacionController._internal();

  /// Inserta una configuración de notificación.
  Future<void> insertarConfiguracion(ConfiguracionNotificacion config) async {
    try {
      await Operaciones.insertarConfiguracionNotificacion(config);
    } catch (e) {
      throw Exception('Error al insertar configuración: $e');
    }
  }

  /// Obtiene una configuración de notificación por ID de planta.
  Future<ConfiguracionNotificacion?> obtenerConfiguracion(int plantaId) async {
    try {
      return await Operaciones.obtenerConfiguracionNotificacion(plantaId);
    } catch (e) {
      throw Exception('Error al obtener configuración: $e');
    }
  }

  /// Actualiza una configuración de notificación existente.
  Future<void> actualizarConfiguracion(ConfiguracionNotificacion config) async {
    try {
      await Operaciones.actualizarConfiguracionNotificacion(config);
    } catch (e) {
      throw Exception('Error al actualizar configuración: $e');
    }
  }

  /// Elimina una configuración de notificación por ID de planta.
  Future<void> eliminarConfiguracion(int plantaId) async {
    try {
      await Operaciones.eliminarConfiguracionNotificacion(plantaId);
    } catch (e) {
      throw Exception('Error al eliminar configuración: $e');
    }
  }
}
