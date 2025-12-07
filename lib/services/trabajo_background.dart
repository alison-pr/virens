import 'package:workmanager/workmanager.dart';
import 'notificacion_service.dart';

// Este es el nombre de la tarea que se ejecutará en segundo plano
const String notificacionesBackgroundTask = "notificacionesBackgroundTask";

void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      switch (task) {
        case notificacionesBackgroundTask:
          // Inicializar el servicio de notificaciones
          await NotificacionService.initialize();

          // Verificar y mostrar notificaciones pendientes
          await NotificacionService()
              .verificarYMostrarNotificacionesPendientes();
          break;
      }
    } catch (e) {
      // Manejar errores silenciosamente en segundo plano
    }
    return Future.value(true);
  });
}

Future<void> iniciarWorkManager() async {
  try {
    await Workmanager().initialize(callbackDispatcher);

    // Programar la tarea para que corra cada 15 minutos (mínimo permitido)
    await Workmanager().registerPeriodicTask(
      notificacionesBackgroundTask, // ID
      notificacionesBackgroundTask, // Nombre
      frequency: Duration(minutes: 15), // Frecuencia mínima
      backoffPolicy: BackoffPolicy.linear, // Política de reintento
      initialDelay: Duration(seconds: 10), // Delay inicial
      constraints: Constraints(
        networkType: NetworkType.connected, // Requiere conexión a internet
        requiresBatteryNotLow: false, // No requiere batería alta
        requiresCharging: false, // No requiere estar cargando
        requiresDeviceIdle: false, // No requiere dispositivo inactivo
        requiresStorageNotLow: false, // No requiere almacenamiento alto
      ),
    );
  } catch (e) {
    // Manejar errores silenciosamente
  }
}

// Método para cancelar todas las tareas programadas
Future<void> cancelarTodasLasTareas() async {
  try {
    await Workmanager().cancelAll();
  } catch (e) {
    // Manejar errores silenciosamente
  }
}

// Método para verificar el estado de WorkManager
Future<bool> verificarEstadoWorkManager() async {
  try {
    // Intentar programar una tarea de prueba
    await Workmanager().registerOneOffTask(
      'test_task',
      'test_task',
      initialDelay: Duration(seconds: 1),
    );

    // Si no hay error, WorkManager está funcionando
    return true;
  } catch (e) {
    return false;
  }
}

// Método para forzar una verificación inmediata
Future<void> forzarVerificacionNotificaciones() async {
  try {
    await Workmanager().registerOneOffTask(
      'verificacion_inmediata',
      notificacionesBackgroundTask,
      initialDelay: Duration(seconds: 1),
    );
  } catch (e) {
    // Manejar errores silenciosamente
  }
}
