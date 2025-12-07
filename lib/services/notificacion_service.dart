import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'dart:math';
import '../models/planta.dart';
import '../models/configuracion_notificacion.dart';
import '../data/operaciones.dart';

class NotificacionService {
  static final NotificacionService _instance = NotificacionService._internal();
  factory NotificacionService() => _instance;
  NotificacionService._internal();

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  // Inicializar el servicio de notificaciones
  static Future<void> initialize() async {
    if (_initialized) return;

    // Inicializar timezone
    tz.initializeTimeZones();

    // Configuración para Android con canales específicos
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Configuración para iOS
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Crear canales de notificación para Android
    await _crearCanalesNotificacion();

    _initialized = true;
  }

  // Crear canales de notificación para Android
  static Future<void> _crearCanalesNotificacion() async {
    if (Platform.isAndroid) {
      // Canal principal para recordatorios de riego
      const AndroidNotificationChannel riegoChannel =
          AndroidNotificationChannel(
            'riego_plantas',
            'Recordatorios de Riego',
            description: 'Recordatorios para regar las plantas',
            importance: Importance.high,
            playSound: true,
            enableVibration: true,
            enableLights: true,
            showBadge: true,
          );

      // Canal para notificaciones de fondo
      const AndroidNotificationChannel backgroundChannel =
          AndroidNotificationChannel(
            'riego_plantas_background',
            'Recordatorios de Riego (Segundo Plano)',
            description: 'Recordatorios automáticos para regar las plantas',
            importance: Importance.high,
            playSound: true,
            enableVibration: true,
            enableLights: true,
            showBadge: true,
          );

      // Canal para confirmaciones
      const AndroidNotificationChannel confirmacionChannel =
          AndroidNotificationChannel(
            'confirmacion_plantas',
            'Confirmaciones de Plantas',
            description: 'Notificaciones de confirmación al añadir plantas',
            importance: Importance.low,
            playSound: true,
            enableVibration: false,
            enableLights: false,
            showBadge: true,
          );

      await _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(riegoChannel);

      await _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(backgroundChannel);

      await _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(confirmacionChannel);
    }
  }

  // Manejar toque en notificación con acciones mejoradas
  static void _onNotificationTapped(NotificationResponse response) async {
    // Si se presionó una acción interactiva, usar el actionId
    final actionId = response.actionId;
    final payload = response.payload;
    
    // Extraer plantaId del payload (formato: 'accion|plantaId')
    int? plantaId;
    if (payload != null) {
      final parts = payload.split('|');
      if (parts.length >= 2) {
        plantaId = int.tryParse(parts[1]);
      }
    }
    
    // Si no hay plantaId, no podemos hacer nada
    if (plantaId == null) return;
    
    // Si hay actionId, significa que se presionó una acción interactiva
    if (actionId != null) {
      // Cancelar la notificación actual inmediatamente para dar feedback visual
      try {
        final config = await Operaciones.obtenerConfiguracionNotificacion(plantaId);
        if (config?.notificationId != null) {
          await _notifications.cancel(config!.notificationId!);
        }
      } catch (e) {
        // Ignorar errores al cancelar
      }
      
      // Ejecutar la acción correspondiente basada en el actionId
      switch (actionId) {
        case 'riego_completado':
          await _marcarRiegoCompletado(plantaId);
          break;
        case 'posponer_riego':
          await _posponerRiego(plantaId);
          break;
        default:
          // Si no es una acción conocida, no hacer nada
          break;
      }
    } else if (payload != null) {
      // Si solo se presionó la notificación (sin acción), manejar según el payload
      final parts = payload.split('|');
      if (parts.length >= 2) {
        final action = parts[0];
        switch (action) {
          case 'riego_completado':
          case 'recordatorio_background':
            await _marcarRiegoCompletado(plantaId);
            break;
          case 'posponer_riego':
            await _posponerRiego(plantaId);
            break;
          case 'ver_planta':
            // Solo navegar a la planta, no hacer nada más
            break;
        }
      }
    }
  }

  // Solicitar permisos completos incluyendo optimización de batería
  static Future<bool> solicitarPermisos() async {
    if (Platform.isAndroid) {
      // Solicitar permiso de notificaciones
      final notificationStatus = await Permission.notification.request();

      // Solicitar permisos adicionales para Android 13+
      if (Platform.isAndroid) {
        await Permission.scheduleExactAlarm.request();
        await Permission.ignoreBatteryOptimizations.request();
      }

      return notificationStatus.isGranted;
    } else if (Platform.isIOS) {
      final result = await _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return result ?? false;
    }
    return true;
  }

  // Solicitar permisos completos (incluye optimización de batería)
  static Future<bool> solicitarPermisosCompletos() async {
    if (Platform.isAndroid) {
      // Solicitar todos los permisos necesarios
      final permisos = [
        Permission.notification,
        Permission.scheduleExactAlarm,
        Permission.ignoreBatteryOptimizations,
      ];

      Map<Permission, PermissionStatus> statuses = await permisos.request();

      // Verificar si todos fueron concedidos
      bool todosPermitidos = true;
      statuses.forEach((permission, status) {
        if (!status.isGranted) {
          todosPermitidos = false;
        }
      });

      return todosPermitidos;
    }
    return await solicitarPermisos();
  }

  // Notificación al añadir planta
  static Future<void> mostrarNotificacionPlantaAnadida(Planta planta) async {
    await initialize();

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'confirmacion_plantas',
          'Confirmaciones de Plantas',
          channelDescription: 'Notificaciones cuando se añade una nueva planta',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
          icon: '@mipmap/ic_launcher',
          actions: <AndroidNotificationAction>[
            AndroidNotificationAction(
              'configurar_riego',
              'Configurar Riego',
              showsUserInterface: true,
            ),
          ],
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      categoryIdentifier: 'planta_anadida',
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final mensaje =
        '¡Planta ${planta.nombre} añadida con éxito! 🌱 No olvides regarla.';

    await _notifications.show(
      Random().nextInt(1000000), // ID único
      '¡Nueva planta añadida!',
      mensaje,
      details,
      payload: 'ver_planta|${planta.id}',
    );

    // Guardar en historial
    await _guardarEnHistorial(planta.id!, mensaje, 'confirmacion');
  }

  // Programar recordatorios de riego mejorado
  static Future<void> programarRecordatoriosRiego(
    Planta planta,
    ConfiguracionNotificacion config,
  ) async {
    await initialize();

    if (!config.notificacionesActivas) return;

    // Cancelar notificaciones anteriores
    if (config.notificationId != null) {
      await _notifications.cancel(config.notificationId!);
    }

    // Generar nuevo ID de notificación
    final notificationId = Random().nextInt(1000000);
    config.notificationId = notificationId;

    // Calcular próxima fecha de riego
    final now = DateTime.now();
    var nextWatering = DateTime(
      now.year,
      now.month,
      now.day,
      config.hora,
      config.minuto,
    );

    // Si la hora ya pasó hoy, programar para el siguiente período
    if (nextWatering.isBefore(now)) {
      nextWatering = nextWatering.add(Duration(hours: config.frecuenciaHoras));
    }

    final mensaje = _generarMensajeRiego(planta.nombre, config.estiloMensaje);

    // Configurar notificación con acciones mejoradas
    final androidDetails = AndroidNotificationDetails(
      'riego_plantas',
      'Recordatorios de Riego',
      channelDescription: 'Recordatorios para regar las plantas',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
      largeIcon: planta.imagen != null
          ? FilePathAndroidBitmap(planta.imagen!)
          : null,
      actions: config.permitirPosponer
          ? <AndroidNotificationAction>[
              AndroidNotificationAction(
                'riego_completado',
                '¡Regada! ✅',
                showsUserInterface: false,
              ),
              AndroidNotificationAction(
                'posponer_riego',
                'Posponer ⏰',
                showsUserInterface: false,
              ),
            ]
          : <AndroidNotificationAction>[
              AndroidNotificationAction(
                'riego_completado',
                '¡Regada! ✅',
                showsUserInterface: false,
              ),
            ],
      fullScreenIntent: true, // Mostrar incluso cuando la app está cerrada
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      categoryIdentifier: 'riego_categoria',
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Programar notificación recurrente con mejor configuración
    await _notifications.zonedSchedule(
      notificationId,
      '¡Hora de regar! 🌱',
      mensaje,
      tz.TZDateTime.from(nextWatering, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: 'riego_completado|${planta.id}',
      matchDateTimeComponents: DateTimeComponents.time,
    );

    // Actualizar configuración en base de datos
    await Operaciones.actualizarConfiguracionNotificacion(config);
  }

  // Generar mensaje según estilo
  static String _generarMensajeRiego(String nombrePlanta, String estilo) {
    switch (estilo) {
      case 'formal':
        return 'Es momento de regar su planta $nombrePlanta. Mantenga un horario regular de riego para su crecimiento óptimo.';
      case 'motivacional':
        return '¡Es hora de nutrir tu $nombrePlanta! 💪 Cada gota cuenta para su crecimiento. ¡Tú puedes!';
      default: // amigable
        return '¡Es hora de regar tu $nombrePlanta! 🌱 Mantenla feliz y saludable.';
    }
  }

  // Marcar riego como completado mejorado
  static Future<void> _marcarRiegoCompletado(int plantaId) async {
    try {
      // Cancelar notificación actual inmediatamente
      final config = await Operaciones.obtenerConfiguracionNotificacion(plantaId);
      if (config?.notificationId != null) {
        await _notifications.cancel(config!.notificationId!);
      }
      
      // Obtener información de la planta
      final plantas = await Operaciones.consultarPlantas(1);
      final planta = plantas.firstWhere(
        (p) => p.id == plantaId,
        orElse: () => Planta(nombre: '', tipo: '', clima: '', descripcion: ''),
      );

      if (planta.id == null) return;

      // Actualizar configuración
      if (config != null) {
        config.ultimaNotificacion = DateTime.now();
        await Operaciones.actualizarConfiguracionNotificacion(config);

        // Guardar en historial
        await _guardarEnHistorial(
          plantaId,
          'Riego completado para ${planta.nombre}',
          'riego',
          completada: true,
        );

        // Reprogramar siguiente riego
        await programarRecordatoriosRiego(planta, config);
      } else {
        // Si no hay configuración, solo guardar en historial
        await _guardarEnHistorial(
          plantaId,
          'Riego completado para ${planta.nombre}',
          'riego',
          completada: true,
        );
      }

      // Mostrar notificación de confirmación inmediata
      await _mostrarConfirmacionRiego(plantaId);
    } catch (e) {
      // Manejar errores silenciosamente pero intentar mostrar confirmación
      try {
        await _mostrarConfirmacionRiego(plantaId);
      } catch (_) {
        // Ignorar errores en confirmación
      }
    }
  }

  // Mostrar confirmación de riego
  static Future<void> _mostrarConfirmacionRiego(int plantaId) async {
    try {
      await initialize();
      
      final plantas = await Operaciones.consultarPlantas(1);
      final planta = plantas.firstWhere(
        (p) => p.id == plantaId,
        orElse: () => Planta(nombre: '', tipo: '', clima: '', descripcion: ''),
      );

      if (planta.id != null) {
        const AndroidNotificationDetails androidDetails =
            AndroidNotificationDetails(
              'confirmacion_plantas',
              'Confirmaciones de Plantas',
              channelDescription: 'Notificaciones de confirmación',
              importance: Importance.high,
              priority: Priority.high,
              showWhen: true,
              icon: '@mipmap/ic_launcher',
              playSound: true,
              enableVibration: true,
            );

        const NotificationDetails details = NotificationDetails(
          android: androidDetails,
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        );

        await _notifications.show(
          Random().nextInt(1000000),
          '¡Riego completado! ✅',
          'Has regado ${planta.nombre} correctamente. ¡Sigue así! 🌱',
          details,
        );
      }
    } catch (e) {
      // Ignorar errores en la confirmación
    }
  }

  // Posponer riego mejorado
  static Future<void> _posponerRiego(int plantaId) async {
    try {
      final config = await Operaciones.obtenerConfiguracionNotificacion(plantaId);
      if (config == null || !config.permitirPosponer) {
        return;
      }

      // Cancelar notificación actual inmediatamente
      if (config.notificationId != null) {
        await _notifications.cancel(config.notificationId!);
      }

      // Obtener información de la planta
      final plantas = await Operaciones.consultarPlantas(1);
      final planta = plantas.firstWhere(
        (p) => p.id == plantaId,
        orElse: () => Planta(nombre: '', tipo: '', clima: '', descripcion: ''),
      );

      if (planta.id == null) return;

      // Calcular nueva hora (2 horas desde ahora)
      final now = DateTime.now();
      final newTime = now.add(const Duration(hours: 2));

      // Actualizar configuración temporalmente para la próxima notificación
      config.hora = newTime.hour;
      config.minuto = newTime.minute;

      // Reprogramar notificación
      await programarRecordatoriosRiego(planta, config);

      // Guardar en historial
      await _guardarEnHistorial(
        plantaId,
        'Riego pospuesto por 2 horas para ${planta.nombre}',
        'recordatorio',
      );

      // Mostrar notificación de posposición con información clara
      await _mostrarNotificacionPosposicion(plantaId, newTime);
    } catch (e) {
      // Manejar errores silenciosamente
    }
  }

  // Mostrar notificación de posposición
  static Future<void> _mostrarNotificacionPosposicion(int plantaId, DateTime nuevaHora) async {
    try {
      await initialize();
      
      final plantas = await Operaciones.consultarPlantas(1);
      final planta = plantas.firstWhere(
        (p) => p.id == plantaId,
        orElse: () => Planta(nombre: '', tipo: '', clima: '', descripcion: ''),
      );

      if (planta.id != null) {
        // Formatear hora para mostrar
        final horaFormateada = '${nuevaHora.hour.toString().padLeft(2, '0')}:${nuevaHora.minute.toString().padLeft(2, '0')}';
        
        const AndroidNotificationDetails androidDetails =
            AndroidNotificationDetails(
              'confirmacion_plantas',
              'Confirmaciones de Plantas',
              channelDescription: 'Notificaciones de confirmación',
              importance: Importance.high,
              priority: Priority.high,
              showWhen: true,
              icon: '@mipmap/ic_launcher',
              playSound: true,
              enableVibration: true,
            );

        const NotificationDetails details = NotificationDetails(
          android: androidDetails,
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        );

        await _notifications.show(
          Random().nextInt(1000000),
          'Riego pospuesto ⏰',
          'Recordatorio para ${planta.nombre} pospuesto. Te recordaremos a las $horaFormateada (en 2 horas).',
          details,
        );
      }
    } catch (e) {
      // Ignorar errores en la confirmación
    }
  }

  // Guardar en historial
  static Future<void> _guardarEnHistorial(
    int plantaId,
    String mensaje,
    String tipo, {
    bool completada = false,
  }) async {
    final historial = HistorialNotificacion(
      plantaId: plantaId,
      fechaEnvio: DateTime.now(),
      mensaje: mensaje,
      tipoNotificacion: tipo,
      completada: completada,
      fechaCompletada: completada ? DateTime.now() : null,
    );

    await Operaciones.insertarHistorialNotificacion(historial);
  }

  // Cancelar todas las notificaciones de una planta
  static Future<void> cancelarNotificacionesPlanta(int plantaId) async {
    final config = await Operaciones.obtenerConfiguracionNotificacion(plantaId);
    if (config?.notificationId != null) {
      await _notifications.cancel(config!.notificationId!);
    }
  }

  // Obtener notificaciones pendientes
  static Future<List<PendingNotificationRequest>>
  obtenerNotificacionesPendientes() async {
    return await _notifications.pendingNotificationRequests();
  }

  // Cancelar todas las notificaciones
  static Future<void> cancelarTodasLasNotificaciones() async {
    await _notifications.cancelAll();
  }

  // Verificar si las notificaciones están habilitadas
  static Future<bool> notificacionesHabilitadas() async {
    if (Platform.isAndroid) {
      return await Permission.notification.isGranted;
    } else if (Platform.isIOS) {
      final result = await _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.checkPermissions();
      return result?.isEnabled ?? false;
    }
    return true;
  }

  // Método para trabajar en segundo plano mejorado
  Future<void> programarRecordatoriosDeFondo() async {
    try {
      // Inicializar el servicio si no está inicializado
      await initialize();

      // Obtener todas las plantas con notificaciones activas
      final plantas = await Operaciones.consultarPlantas(1);

      for (final planta in plantas) {
        final config = await Operaciones.obtenerConfiguracionNotificacion(
          planta.id!,
        );
        if (config != null && config.notificacionesActivas) {
          // Verificar si es hora de enviar una notificación
          final ahora = DateTime.now();
          final ultimaNotificacion = config.ultimaNotificacion;

          bool debeEnviarNotificacion = false;

          if (ultimaNotificacion == null) {
            // Primera notificación
            debeEnviarNotificacion = true;
          } else {
            // Verificar si ha pasado el tiempo necesario según la frecuencia
            final tiempoTranscurrido = ahora.difference(ultimaNotificacion);
            final frecuenciaRequerida = Duration(hours: config.frecuenciaHoras);

            if (tiempoTranscurrido >= frecuenciaRequerida) {
              debeEnviarNotificacion = true;
            }
          }

          if (debeEnviarNotificacion) {
            // Enviar notificación inmediata
            await _enviarNotificacionInmediata(planta, config);

            // Actualizar la última notificación
            config.ultimaNotificacion = ahora;
            await Operaciones.actualizarConfiguracionNotificacion(config);
          }
        }
      }
    } catch (e) {
      // Manejar errores silenciosamente en segundo plano
    }
  }

  // Enviar notificación inmediata mejorada
  static Future<void> _enviarNotificacionInmediata(
    Planta planta,
    ConfiguracionNotificacion config,
  ) async {
    final mensaje = _generarMensajeRiego(planta.nombre, config.estiloMensaje);
    final notificationId = Random().nextInt(1000000);

    // Configurar notificación con acciones
    final androidDetails = AndroidNotificationDetails(
      'riego_plantas_background',
      'Recordatorios de Riego (Segundo Plano)',
      channelDescription: 'Recordatorios automáticos para regar las plantas',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
      largeIcon: planta.imagen != null
          ? FilePathAndroidBitmap(planta.imagen!)
          : null,
      actions: config.permitirPosponer
          ? <AndroidNotificationAction>[
              AndroidNotificationAction(
                'riego_completado',
                '¡Regada! ✅',
                showsUserInterface: false,
              ),
              AndroidNotificationAction(
                'posponer_riego',
                'Posponer ⏰',
                showsUserInterface: false,
              ),
            ]
          : <AndroidNotificationAction>[
              AndroidNotificationAction(
                'riego_completado',
                '¡Regada! ✅',
                showsUserInterface: false,
              ),
            ],
      fullScreenIntent: true,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      categoryIdentifier: 'riego_categoria',
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Mostrar notificación
    await _notifications.show(
      notificationId,
      '¡Hora de regar! 🌱',
      mensaje,
      details,
      payload: 'recordatorio_background|${planta.id}',
    );

    // Guardar en historial
    await _guardarEnHistorial(planta.id!, mensaje, 'recordatorio');
  }

  // Método para verificar y reprogramar notificaciones al iniciar la app
  static Future<void> verificarYReprogramarNotificaciones() async {
    try {
      await initialize();

      // Obtener todas las plantas
      final plantas = await Operaciones.consultarPlantas(1);

      for (final planta in plantas) {
        final config = await Operaciones.obtenerConfiguracionNotificacion(
          planta.id!,
        );
        if (config != null && config.notificacionesActivas) {
          // Verificar si hay notificaciones programadas para esta planta
          final notificacionesPendientes =
              await obtenerNotificacionesPendientes();
          bool tieneNotificacionProgramada = false;

          for (final notificacion in notificacionesPendientes) {
            if (notificacion.payload != null &&
                notificacion.payload!.contains('|${planta.id}')) {
              tieneNotificacionProgramada = true;
              break;
            }
          }

          // Si no hay notificación programada, reprogramar
          if (!tieneNotificacionProgramada) {
            await programarRecordatoriosRiego(planta, config);
          }
        }
      }
    } catch (e) {
      // Manejar errores silenciosamente
    }
  }

  // Método para verificar si las notificaciones están funcionando
  static Future<bool> verificarEstadoNotificaciones() async {
    try {
      final notificacionesPendientes = await obtenerNotificacionesPendientes();
      final permisosConcedidos = await notificacionesHabilitadas();

      return notificacionesPendientes.isNotEmpty && permisosConcedidos;
    } catch (e) {
      return false;
    }
  }

  // Método para verificar y mostrar notificaciones pendientes (usado por WorkManager)
  Future<void> verificarYMostrarNotificacionesPendientes() async {
    try {
      // Obtener todas las plantas
      final plantas = await Operaciones.consultarPlantas(1);

      for (final planta in plantas) {
        final config = await Operaciones.obtenerConfiguracionNotificacion(
          planta.id!,
        );

        if (config != null && config.notificacionesActivas) {
          // Verificar si es hora de mostrar la notificación
          final ahora = DateTime.now();
          final ultimaNotificacion = config.ultimaNotificacion;

          bool debeMostrarNotificacion = false;

          if (ultimaNotificacion == null) {
            // Primera notificación - verificar si es la hora programada
            final horaProgramada = DateTime(
              ahora.year,
              ahora.month,
              ahora.day,
              config.hora,
              config.minuto,
            );

            // Si estamos en la hora programada (con tolerancia de 15 minutos)
            final diferencia = ahora.difference(horaProgramada).abs();
            if (diferencia.inMinutes <= 15) {
              debeMostrarNotificacion = true;
            }
          } else {
            // Verificar si ha pasado el tiempo necesario según la frecuencia
            final tiempoTranscurrido = ahora.difference(ultimaNotificacion);
            final frecuenciaRequerida = Duration(hours: config.frecuenciaHoras);

            if (tiempoTranscurrido >= frecuenciaRequerida) {
              debeMostrarNotificacion = true;
            }
          }

          if (debeMostrarNotificacion) {
            // Mostrar notificación inmediata
            await _enviarNotificacionInmediata(planta, config);

            // Actualizar la última notificación
            config.ultimaNotificacion = ahora;
            await Operaciones.actualizarConfiguracionNotificacion(config);
          }
        }
      }
    } catch (e) {
      // Manejar errores silenciosamente en segundo plano
    }
  }

  // Método para solicitar permisos de batería
  static Future<bool> solicitarPermisosBateria() async {
    if (Platform.isAndroid) {
      final batteryStatus = await Permission.ignoreBatteryOptimizations
          .request();
      return batteryStatus.isGranted;
    }
    return true;
  }
}
