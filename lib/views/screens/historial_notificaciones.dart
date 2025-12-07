import 'package:flutter/material.dart';
import '../../models/configuracion_notificacion.dart';
import '../../models/planta.dart';
import '../../models/note.dart';
import '../../data/operaciones.dart';

class HistorialNotificaciones extends StatefulWidget {
  final Note? usuario;

  const HistorialNotificaciones({super.key, this.usuario});

  @override
  State<HistorialNotificaciones> createState() =>
      _HistorialNotificacionesState();
}

class _HistorialNotificacionesState extends State<HistorialNotificaciones>
    with SingleTickerProviderStateMixin {
  List<HistorialNotificacion> _historial = [];
  Map<int, Planta> _plantas = {};
  bool _isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _cargarHistorial();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _cargarHistorial() async {
    try {
      // Cargar historial
      final historial = await Operaciones.obtenerTodoHistorialNotificaciones();

      // Cargar plantas
      List<Planta> plantas = [];
      if (widget.usuario?.id != null) {
        plantas = await Operaciones.consultarPlantas(widget.usuario!.id!);
      }
      final plantasMap = <int, Planta>{};
      for (final planta in plantas) {
        if (planta.id != null) {
          plantasMap[planta.id!] = planta;
        }
      }

      if (mounted) {
        setState(() {
          _historial = historial;
          _plantas = plantasMap;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        // Mostrar error al usuario si hay un problema
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar historial: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _limpiarHistorial() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpiar historial'),
        content: const Text(
          '¿Estás seguro de que quieres eliminar todo el historial de notificaciones? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Limpiar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        // Mostrar indicador de carga
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Limpiar todo el historial
        final registrosEliminados = await Operaciones.limpiarTodoHistorial();
        
        // Recargar historial
        await _cargarHistorial();

        // Cerrar indicador de carga
        if (mounted) {
          Navigator.pop(context);
        }

        // Mostrar mensaje de éxito
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                registrosEliminados > 0
                    ? 'Se eliminaron $registrosEliminados registro(s) del historial'
                    : 'No se encontraron registros antiguos para eliminar',
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        // Cerrar indicador de carga si está abierto
        if (mounted) {
          Navigator.pop(context);
        }

        // Mostrar mensaje de error
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al limpiar historial: ${e.toString()}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    }
  }

  List<HistorialNotificacion> _filtrarHistorial(String filtro) {
    switch (filtro) {
      case 'confirmacion':
        return _historial
            .where((h) => h.tipoNotificacion == 'confirmacion')
            .toList();
      case 'riego':
        return _historial.where((h) => h.tipoNotificacion == 'riego').toList();
      case 'recordatorio':
        return _historial
            .where((h) => h.tipoNotificacion == 'recordatorio')
            .toList();
      default:
        return _historial;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.green[50],
      appBar: AppBar(
        backgroundColor: isDark ? Colors.grey[850] : Colors.white,
        elevation: 0,
        title: Text(
          'Historial de Notificaciones',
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
          IconButton(
            icon: const Icon(Icons.cleaning_services),
            onPressed: _limpiarHistorial,
            tooltip: 'Limpiar historial antiguo',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: isDark ? Colors.white : Colors.green[800],
          unselectedLabelColor: isDark ? Colors.white60 : Colors.green[400],
          indicatorColor: Colors.green[600],
          tabs: const [
            Tab(icon: Icon(Icons.all_inclusive), text: 'Todas'),
            Tab(icon: Icon(Icons.check_circle), text: 'Confirmaciones'),
            Tab(icon: Icon(Icons.water_drop), text: 'Riego'),
            Tab(icon: Icon(Icons.schedule), text: 'Recordatorios'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildHistorialList('todos'),
                _buildHistorialList('confirmacion'),
                _buildHistorialList('riego'),
                _buildHistorialList('recordatorio'),
              ],
            ),
    );
  }

  Widget _buildHistorialList(String filtro) {
    final historialFiltrado = _filtrarHistorial(filtro);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (historialFiltrado.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              size: 64,
              color: isDark ? Colors.white38 : Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No hay notificaciones en el historial',
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.white60 : Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _cargarHistorial,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: historialFiltrado.length,
        itemBuilder: (context, index) {
          final notificacion = historialFiltrado[index];
          final planta = _plantas[notificacion.plantaId];

          return _buildNotificationCard(notificacion, planta, isDark);
        },
      ),
    );
  }

  Widget _buildNotificationCard(
    HistorialNotificacion notificacion,
    Planta? planta,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: isDark ? Colors.black26 : Colors.green.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado con planta y tipo
            Row(
              children: [
                // Icono según tipo de notificación
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    // ignore: deprecated_member_use
                    color: _getTipoColor(
                      notificacion.tipoNotificacion,
                    // ignore: deprecated_member_use
                    ).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getTipoIcon(notificacion.tipoNotificacion),
                    color: _getTipoColor(notificacion.tipoNotificacion),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        planta?.nombre ?? 'Planta eliminada',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      Text(
                        _getTipoTexto(notificacion.tipoNotificacion),
                        style: TextStyle(
                          color: _getTipoColor(notificacion.tipoNotificacion),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Estado de completado
                if (notificacion.tipoNotificacion == 'riego')
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: notificacion.completada
                          // ignore: deprecated_member_use
                          ? Colors.green.withOpacity(0.1)
                          // ignore: deprecated_member_use
                          : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          notificacion.completada
                              ? Icons.check_circle
                              : Icons.pending,
                          size: 14,
                          color: notificacion.completada
                              ? Colors.green
                              : Colors.orange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          notificacion.completada ? 'Completado' : 'Pendiente',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: notificacion.completada
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Mensaje de la notificación
            Text(
              notificacion.mensaje,
              style: TextStyle(
                color: isDark ? Colors.white70 : Colors.grey[700],
                fontSize: 14,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 12),

            // Información de tiempo
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 14,
                  color: isDark ? Colors.white54 : Colors.grey[500],
                ),
                const SizedBox(width: 4),
                Text(
                  _formatearFecha(notificacion.fechaEnvio),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white54 : Colors.grey[500],
                  ),
                ),
                if (notificacion.completada &&
                    notificacion.fechaCompletada != null) ...[
                  const SizedBox(width: 16),
                  Icon(Icons.check, size: 14, color: Colors.green),
                  const SizedBox(width: 4),
                  Text(
                    'Completado: ${_formatearFecha(notificacion.fechaCompletada!)}',
                    style: const TextStyle(fontSize: 12, color: Colors.green),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getTipoIcon(String tipo) {
    switch (tipo) {
      case 'confirmacion':
        return Icons.add_circle;
      case 'riego':
        return Icons.water_drop;
      case 'recordatorio':
        return Icons.schedule;
      default:
        return Icons.notifications;
    }
  }

  Color _getTipoColor(String tipo) {
    switch (tipo) {
      case 'confirmacion':
        return Colors.green;
      case 'riego':
        return Colors.blue;
      case 'recordatorio':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getTipoTexto(String tipo) {
    switch (tipo) {
      case 'confirmacion':
        return 'PLANTA AÑADIDA';
      case 'riego':
        return 'RECORDATORIO DE RIEGO';
      case 'recordatorio':
        return 'RECORDATORIO GENERAL';
      default:
        return 'NOTIFICACIÓN';
    }
  }

  String _formatearFecha(DateTime fecha) {
    final now = DateTime.now();
    final difference = now.difference(fecha);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Ahora mismo';
        }
        return 'Hace ${difference.inMinutes} min';
      }
      return 'Hace ${difference.inHours}h';
    } else if (difference.inDays == 1) {
      return 'Ayer ${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays} días';
    } else {
      return '${fecha.day}/${fecha.month}/${fecha.year}';
    }
  }
}
