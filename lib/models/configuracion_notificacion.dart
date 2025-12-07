class ConfiguracionNotificacion {
  int? id;
  int plantaId;
  bool notificacionesActivas;
  int frecuenciaHoras; // Frecuencia en horas
  int hora; // Hora del día (0-23)
  int minuto; // Minuto (0-59)
  String estiloMensaje; // 'amigable', 'formal', 'motivacional'
  DateTime? ultimaNotificacion;
  bool permitirPosponer;
  int? notificationId; // ID único para las notificaciones programadas

  ConfiguracionNotificacion({
    this.id,
    required this.plantaId,
    this.notificacionesActivas = true,
    this.frecuenciaHoras = 48, // Por defecto cada 2 días
    this.hora = 8, // Por defecto a las 8:00 AM
    this.minuto = 0,
    this.estiloMensaje = 'amigable',
    this.ultimaNotificacion,
    this.permitirPosponer = true,
    this.notificationId,
  });

  factory ConfiguracionNotificacion.fromMap(Map<String, dynamic> map) {
    return ConfiguracionNotificacion(
      id: map['id'],
      plantaId: map['planta_id'],
      notificacionesActivas: map['notificaciones_activas'] == 1,
      frecuenciaHoras: map['frecuencia_horas'],
      hora: map['hora'],
      minuto: map['minuto'],
      estiloMensaje: map['estilo_mensaje'],
      ultimaNotificacion: map['ultima_notificacion'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['ultima_notificacion'])
          : null,
      permitirPosponer: map['permitir_posponer'] == 1,
      notificationId: map['notification_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'planta_id': plantaId,
      'notificaciones_activas': notificacionesActivas ? 1 : 0,
      'frecuencia_horas': frecuenciaHoras,
      'hora': hora,
      'minuto': minuto,
      'estilo_mensaje': estiloMensaje,
      'ultima_notificacion': ultimaNotificacion?.millisecondsSinceEpoch,
      'permitir_posponer': permitirPosponer ? 1 : 0,
      'notification_id': notificationId,
    };
  }
}

class HistorialNotificacion {
  int? id;
  int plantaId;
  DateTime fechaEnvio;
  String mensaje;
  String tipoNotificacion; // 'riego', 'confirmacion', 'recordatorio'
  bool completada;
  DateTime? fechaCompletada;

  HistorialNotificacion({
    this.id,
    required this.plantaId,
    required this.fechaEnvio,
    required this.mensaje,
    required this.tipoNotificacion,
    this.completada = false,
    this.fechaCompletada,
  });

  factory HistorialNotificacion.fromMap(Map<String, dynamic> map) {
    return HistorialNotificacion(
      id: map['id'],
      plantaId: map['planta_id'],
      fechaEnvio: DateTime.fromMillisecondsSinceEpoch(map['fecha_envio']),
      mensaje: map['mensaje'],
      tipoNotificacion: map['tipo_notificacion'],
      completada: map['completada'] == 1,
      fechaCompletada: map['fecha_completada'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['fecha_completada'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'planta_id': plantaId,
      'fecha_envio': fechaEnvio.millisecondsSinceEpoch,
      'mensaje': mensaje,
      'tipo_notificacion': tipoNotificacion,
      'completada': completada ? 1 : 0,
      'fecha_completada': fechaCompletada?.millisecondsSinceEpoch,
    };
  }
}
