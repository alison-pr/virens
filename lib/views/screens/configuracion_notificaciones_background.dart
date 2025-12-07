import 'package:flutter/material.dart';
import '../../services/notificacion_service.dart';
import '../../services/trabajo_background.dart';

class ConfiguracionNotificacionesBackground extends StatefulWidget {
  const ConfiguracionNotificacionesBackground({super.key});

  @override
  ConfiguracionNotificacionesBackgroundState createState() =>
      ConfiguracionNotificacionesBackgroundState();
}

class ConfiguracionNotificacionesBackgroundState
    extends State<ConfiguracionNotificacionesBackground> {
  bool _notificacionesHabilitadas = false;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _verificarEstadoNotificaciones();
  }

  Future<void> _verificarEstadoNotificaciones() async {
    final habilitadas = await NotificacionService.notificacionesHabilitadas();
    setState(() {
      _notificacionesHabilitadas = habilitadas;
      _cargando = false;
    });
  }

  Future<void> _configurarNotificacionesBackground() async {
    setState(() => _cargando = true);

    try {
      // Solicitar todos los permisos necesarios
      final permisosOtorgados =
          await NotificacionService.solicitarPermisosCompletos();

      if (permisosOtorgados) {
        // Reinicializar WorkManager con configuración actualizada
        await iniciarWorkManager();

        setState(() => _notificacionesHabilitadas = true);

        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Notificaciones en segundo plano activadas'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ No se pudieron otorgar todos los permisos'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notificaciones en Segundo Plano'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Información explicativa
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue),
                        SizedBox(width: 8),
                        Text(
                          '¿Qué son las notificaciones en segundo plano?',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Las notificaciones en segundo plano te permiten recibir recordatorios de riego incluso cuando la aplicación esté cerrada. '
                      'Esto es especialmente útil para no olvidar cuidar tus plantas.',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Estado actual
            Card(
              color: _notificacionesHabilitadas
                  ? Colors.green[50]
                  : Colors.red[50],
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Icon(
                      _notificacionesHabilitadas
                          ? Icons.check_circle
                          : Icons.cancel,
                      color: _notificacionesHabilitadas
                          ? Colors.green
                          : Colors.red,
                      size: 32,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _notificacionesHabilitadas
                                ? 'Notificaciones Activas'
                                : 'Notificaciones Inactivas',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: _notificacionesHabilitadas
                                  ? Colors.green[700]
                                  : Colors.red[700],
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            _notificacionesHabilitadas
                                ? 'Recibirás recordatorios incluso con la app cerrada'
                                : 'Activa las notificaciones para no olvidar tus plantas',
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Permisos requeridos
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Permisos requeridos:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 12),
                    _buildPermisoItem(
                      Icons.notifications,
                      'Notificaciones',
                      'Para mostrar recordatorios',
                    ),
                    _buildPermisoItem(
                      Icons.access_time,
                      'Alarmas exactas',
                      'Para programar recordatorios precisos',
                    ),
                    _buildPermisoItem(
                      Icons.battery_std,
                      'Ignorar optimización de batería',
                      'Para funcionar en segundo plano',
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 30),

            // Botón de configuración
            if (_cargando)
              Center(child: CircularProgressIndicator())
            else
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _notificacionesHabilitadas
                      ? null
                      : _configurarNotificacionesBackground,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _notificacionesHabilitadas
                        ? Colors.grey
                        : Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    _notificacionesHabilitadas
                        ? '✅ Ya configurado'
                        : '🔧 Configurar notificaciones',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

            SizedBox(height: 20),

            // Nota importante
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                border: Border.all(color: Colors.orange[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber, color: Colors.orange[700]),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Importante: En algunos dispositivos Android, es posible que necesites permitir manualmente que la aplicación funcione en segundo plano desde la configuración del sistema.',
                      style: TextStyle(fontSize: 13, color: Colors.orange[800]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermisoItem(IconData icon, String titulo, String descripcion) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.green[600]),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                ),
                Text(
                  descripcion,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
