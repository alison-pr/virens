import 'package:flutter/material.dart';
import '../../services/notificacion_service.dart';
import '../../services/trabajo_background.dart';
import '../../data/operaciones.dart';
import '../../models/planta.dart';
import '../../models/note.dart';

class DiagnosticoNotificaciones extends StatefulWidget {
  final Note? usuario;

  const DiagnosticoNotificaciones({super.key, this.usuario});

  @override
  State<DiagnosticoNotificaciones> createState() =>
      _DiagnosticoNotificacionesState();
}

class _DiagnosticoNotificacionesState extends State<DiagnosticoNotificaciones> {
  bool _isLoading = false;
  Map<String, dynamic> _diagnostico = {};

  @override
  void initState() {
    super.initState();
    _realizarDiagnostico();
  }

  Future<void> _realizarDiagnostico() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Verificar permisos de notificaciones
      final permisosNotificaciones =
          await NotificacionService.notificacionesHabilitadas();

      // Verificar estado de WorkManager
      final workManagerFuncionando = await verificarEstadoWorkManager();

      // Obtener notificaciones pendientes
      final notificacionesPendientes =
          await NotificacionService.obtenerNotificacionesPendientes();

      // Obtener plantas con notificaciones activas
      List<Planta> plantas = [];
      if (widget.usuario?.id != null) {
        plantas = await Operaciones.consultarPlantas(widget.usuario!.id!);
      }
      List<Planta> plantasConNotificaciones = [];

      for (final planta in plantas) {
        final config = await Operaciones.obtenerConfiguracionNotificacion(
          planta.id!,
        );
        if (config != null && config.notificacionesActivas) {
          plantasConNotificaciones.add(planta);
        }
      }

      setState(() {
        _diagnostico = {
          'permisosNotificaciones': permisosNotificaciones,
          'workManagerFuncionando': workManagerFuncionando,
          'notificacionesPendientes': notificacionesPendientes.length,
          'plantasConNotificaciones': plantasConNotificaciones.length,
          'plantas': plantasConNotificaciones,
          'notificacionesPendientesDetalle': notificacionesPendientes,
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _diagnostico = {'error': e.toString()};
        _isLoading = false;
      });
    }
  }

  Future<void> _reprogramarNotificaciones() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await NotificacionService.verificarYReprogramarNotificaciones();
      await _realizarDiagnostico();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notificaciones reprogramadas correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al reprogramar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnóstico de Notificaciones'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _realizarDiagnostico,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _diagnostico.containsKey('error')
          ? _buildErrorWidget()
          : _buildDiagnosticoWidget(),
      floatingActionButton: FloatingActionButton(
        onPressed: _reprogramarNotificaciones,
        backgroundColor: Colors.green,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Error en el diagnóstico',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            _diagnostico['error'],
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosticoWidget() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSeccion('Estado General', [
            _buildItemEstado(
              'Permisos de Notificaciones',
              _diagnostico['permisosNotificaciones'],
              'Los permisos de notificación están concedidos',
              'Los permisos de notificación no están concedidos',
            ),
            _buildItemEstado(
              'WorkManager Funcionando',
              _diagnostico['workManagerFuncionando'],
              'WorkManager está configurado correctamente',
              'WorkManager no está funcionando correctamente',
            ),
          ]),

          const SizedBox(height: 24),

          _buildSeccion('Notificaciones', [
            _buildItemInfo(
              'Notificaciones Pendientes',
              '${_diagnostico['notificacionesPendientes']}',
            ),
            _buildItemInfo(
              'Plantas con Notificaciones',
              '${_diagnostico['plantasConNotificaciones']}',
            ),
          ]),

          if (_diagnostico['plantasConNotificaciones'] > 0) ...[
            const SizedBox(height: 24),
            _buildSeccion('Plantas con Notificaciones Activas', [
              ...(_diagnostico['plantas'] as List<Planta>).map(
                (planta) => _buildItemInfo(planta.nombre, 'ID: ${planta.id}'),
              ),
            ]),
          ],

          if (_diagnostico['notificacionesPendientes'] > 0) ...[
            const SizedBox(height: 24),
            _buildSeccion('Notificaciones Pendientes Detalladas', [
              ...(_diagnostico['notificacionesPendientesDetalle'] as List).map(
                (notif) =>
                    _buildItemInfo('ID: ${notif.id}', 'Título: ${notif.title}'),
              ),
            ]),
          ],

          const SizedBox(height: 24),

          _buildSeccion('Acciones', [
            _buildBotonAccion(
              'Reprogramar Notificaciones',
              Icons.refresh,
              Colors.green,
              _reprogramarNotificaciones,
            ),
            _buildBotonAccion(
              'Verificar Estado',
              Icons.check_circle,
              Colors.blue,
              _realizarDiagnostico,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSeccion(String titulo, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 8),
        ...children,
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildItemEstado(
    String titulo,
    bool estado,
    String mensajeExito,
    String mensajeError,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: estado ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: estado ? Colors.green : Colors.red, width: 1),
      ),
      child: Row(
        children: [
          Icon(
            estado ? Icons.check_circle : Icons.error,
            color: estado ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  estado ? mensajeExito : mensajeError,
                  style: TextStyle(
                    color: estado ? Colors.green.shade700 : Colors.red.shade700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemInfo(String titulo, String valor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  valor,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotonAccion(
    String titulo,
    IconData icono,
    Color color,
    VoidCallback onPressed,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icono, color: Colors.white),
        label: Text(titulo, style: const TextStyle(color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}
