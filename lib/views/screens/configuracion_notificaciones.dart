import 'package:flutter/material.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import '../../models/planta.dart';
import '../../models/configuracion_notificacion.dart';
import '../../services/notificacion_service.dart';
import '../../services/trabajo_background.dart';
import '../../data/operaciones.dart';

class ConfiguracionNotificaciones extends StatefulWidget {
  final Planta planta;

  const ConfiguracionNotificaciones({super.key, required this.planta});

  @override
  State<ConfiguracionNotificaciones> createState() =>
      _ConfiguracionNotificacionesState();
}

class _ConfiguracionNotificacionesState
    extends State<ConfiguracionNotificaciones> {
  late ConfiguracionNotificacion _config;
  bool _isLoading = true;
  bool _hasPermissions = false;

  final List<int> _frecuenciasHoras = [
    12,
    24,
    48,
    72,
    168,
  ]; // 12h, 1d, 2d, 3d, 1semana
  final List<String> _frecuenciasTexto = [
    '12 horas',
    '1 día',
    '2 días',
    '3 días',
    '1 semana',
  ];
  final List<String> _estilos = ['amigable', 'formal', 'motivacional'];

  @override
  void initState() {
    super.initState();
    _cargarConfiguracion();
    _verificarPermisos();
  }

  Future<void> _cargarConfiguracion() async {
    try {
      ConfiguracionNotificacion? config =
          await Operaciones.obtenerConfiguracionNotificacion(widget.planta.id!);

      if (config == null) {
        // Crear configuración por defecto
        config = ConfiguracionNotificacion(plantaId: widget.planta.id!);
        await Operaciones.insertarConfiguracionNotificacion(config);
      }

      setState(() {
        _config = config!;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _config = ConfiguracionNotificacion(plantaId: widget.planta.id!);
        _isLoading = false;
      });
    }
  }

  Future<void> _verificarPermisos() async {
    final hasPermissions =
        await NotificacionService.notificacionesHabilitadas();
    setState(() {
      _hasPermissions = hasPermissions;
    });
  }

  Future<void> _solicitarPermisos() async {
    final granted = await NotificacionService.solicitarPermisosCompletos();
    setState(() {
      _hasPermissions = granted;
    });

    if (!granted) {
      // ignore: use_build_context_synchronously
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Permisos necesarios'),
          content: const Text(
            'Para que las notificaciones funcionen correctamente cuando la aplicación está cerrada, necesitas:\n\n'
            '• Permitir notificaciones\n'
            '• Permitir que la app ignore la optimización de batería\n\n'
            'Esto asegura que los recordatorios de riego aparezcan a tiempo.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
    }
  }

  // ignore: unused_element
  Future<void> _abrirConfiguracionBateria() async {
    // Abrir configuración de batería del dispositivo
    await openAppSettings();
  }

  Future<void> _guardarConfiguracion() async {
    try {
      await Operaciones.actualizarConfiguracionNotificacion(_config);

      if (_config.notificacionesActivas && _hasPermissions) {
        await NotificacionService.programarRecordatoriosRiego(
          widget.planta,
          _config,
        );

        // Asegurar que WorkManager esté funcionando
        await iniciarWorkManager();
      } else {
        await NotificacionService.cancelarNotificacionesPlanta(
          widget.planta.id!,
        );
      }

      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Configuración guardada correctamente'),
          backgroundColor: Colors.green,
        ),
      );

      // ignore: use_build_context_synchronously
      Navigator.pop(context);
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark ? Colors.grey[900] : Colors.green[50],
        appBar: AppBar(
          backgroundColor: isDark ? Colors.grey[850] : Colors.white,
          title: Text(
            'Configurar Notificaciones',
            style: TextStyle(color: isDark ? Colors.white : Colors.green[800]),
          ),
          iconTheme: IconThemeData(
            color: isDark ? Colors.white : Colors.green[700],
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.green[50],
      appBar: AppBar(
        backgroundColor: isDark ? Colors.grey[850] : Colors.white,
        elevation: 0,
        title: Text(
          'Notificaciones de ${widget.planta.nombre}',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.green[800],
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.green[700],
        ),
        actions: [
          TextButton(
            onPressed: _guardarConfiguracion,
            child: Text(
              'Guardar',
              style: TextStyle(
                color: Colors.green[600],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Tarjeta de información de la planta
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[850] : Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: isDark
                        ? Colors.black26
                        // ignore: deprecated_member_use
                        : Colors.green.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.green[100],
                    backgroundImage: widget.planta.imagen?.isNotEmpty == true
                        ? FileImage(File(widget.planta.imagen!))
                        : const AssetImage("assets/images/logoanime.png")
                              as ImageProvider,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.planta.nombre,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        Text(
                          widget.planta.tipo,
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Configuración principal
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[850] : Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: isDark
                        ? Colors.black26
                        // ignore: deprecated_member_use
                        : Colors.green.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Activar/Desactivar notificaciones
                  Row(
                    children: [
                      Icon(
                        Icons.notifications_active,
                        color: Colors.green[600],
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Activar recordatorios de riego',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      Switch(
                        value: _config.notificacionesActivas && _hasPermissions,
                        onChanged: _hasPermissions
                            ? (value) {
                                setState(() {
                                  _config.notificacionesActivas = value;
                                });
                              }
                            : null,
                        activeColor: Colors.green[600],
                      ),
                    ],
                  ),

                  if (!_hasPermissions) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.warning, color: Colors.orange[700]),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Permisos necesarios',
                                  style: TextStyle(
                                    color: Colors.orange[700],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Para que las notificaciones funcionen cuando la app está cerrada, necesitas:',
                            style: TextStyle(color: Colors.orange[700]),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '• Permitir notificaciones\n'
                            '• Permitir que la app ignore la optimización de batería',
                            style: TextStyle(
                              color: Colors.orange[700],
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _solicitarPermisos,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green[600],
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Habilitar Permisos'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (_config.notificacionesActivas && _hasPermissions) ...[
                    const Divider(height: 32),

                    // Frecuencia de riego
                    Text(
                      'Frecuencia de riego',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: _config.frecuenciaHoras,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.schedule,
                          color: Colors.green[600],
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        filled: true,
                        fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
                      ),
                      items: _frecuenciasHoras.map((horas) {
                        final index = _frecuenciasHoras.indexOf(horas);
                        return DropdownMenuItem(
                          value: horas,
                          child: Text(_frecuenciasTexto[index]),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _config.frecuenciaHoras = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 20),

                    // Hora del recordatorio
                    Text(
                      'Hora del recordatorio',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final TimeOfDay? picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: _config.hora,
                            minute: _config.minuto,
                          ),
                        );
                        if (picked != null) {
                          setState(() {
                            _config.hora = picked.hour;
                            _config.minuto = picked.minute;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[400]!),
                          borderRadius: BorderRadius.circular(10),
                          color: isDark ? Colors.grey[800] : Colors.grey[50],
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.access_time, color: Colors.green[600]),
                            const SizedBox(width: 12),
                            Text(
                              '${_config.hora.toString().padLeft(2, '0')}:${_config.minuto.toString().padLeft(2, '0')}',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.arrow_drop_down,
                              color: Colors.grey[600],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Estilo del mensaje
                    Text(
                      'Estilo del mensaje',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _config.estiloMensaje,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.message,
                          color: Colors.green[600],
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        filled: true,
                        fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
                      ),
                      items: _estilos.map((estilo) {
                        return DropdownMenuItem(
                          value: estilo,
                          child: Text(_getNombreEstilo(estilo)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _config.estiloMensaje = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 20),

                    // Permitir posponer
                    Row(
                      children: [
                        Icon(Icons.snooze, color: Colors.green[600], size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Permitir posponer recordatorios',
                            style: TextStyle(
                              fontSize: 16,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                        Switch(
                          value: _config.permitirPosponer,
                          onChanged: (value) {
                            setState(() {
                              _config.permitirPosponer = value;
                            });
                          },
                          activeColor: Colors.green[600],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Vista previa del mensaje
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.green[50],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isDark
                              ? Colors.grey[600]!
                              : Colors.green[200]!,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Vista previa del mensaje:',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.green[800],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _getPreviewMessage(),
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white70
                                  : Colors.green[700],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getNombreEstilo(String estilo) {
    switch (estilo) {
      case 'formal':
        return 'Formal';
      case 'motivacional':
        return 'Motivacional';
      default:
        return 'Amigable';
    }
  }

  String _getPreviewMessage() {
    switch (_config.estiloMensaje) {
      case 'formal':
        return 'Es momento de regar su planta ${widget.planta.nombre}. Mantenga un horario regular de riego para su crecimiento óptimo.';
      case 'motivacional':
        return '¡Es hora de nutrir tu ${widget.planta.nombre}! 💪 Cada gota cuenta para su crecimiento. ¡Tú puedes!';
      default:
        return '¡Es hora de regar tu ${widget.planta.nombre}! 🌱 Mantenla feliz y saludable.';
    }
  }
}
