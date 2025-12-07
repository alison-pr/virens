import 'package:flutter/material.dart';
import 'diagnostico_notificaciones.dart';

class Configuracion extends StatelessWidget {
  final ValueNotifier<bool> darkModeNotifier;
  const Configuracion({super.key, required this.darkModeNotifier});

  @override
  Widget build(BuildContext context) {
    final isDark = darkModeNotifier.value;
    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.green[50],
      appBar: AppBar(
        backgroundColor: isDark ? Colors.grey[850] : Colors.white,
        elevation: 0,
        title: Text(
          'Configuración',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.green[800],
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.green[700]),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.dark_mode, color: isDark ? Colors.yellow[700] : Colors.green[700]),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Modo oscuro',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.green[900],
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: darkModeNotifier,
                  builder: (context, value, _) {
                    return Switch(
                      value: value,
                      onChanged: (val) => darkModeNotifier.value = val,
                      activeColor: Colors.green,
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Cambia el tema de la aplicación entre modo claro y oscuro.',
              style: TextStyle(
                color: isDark ? Colors.white70 : Colors.green[800],
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 32),
            // Botón para diagnóstico de notificaciones
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DiagnosticoNotificaciones(),
                    ),
                  );
                },
                icon: Icon(Icons.notifications_active, color: Colors.white),
                label: Text(
                  'Diagnóstico de Notificaciones',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Verifica el estado de las notificaciones y soluciona problemas.',
              style: TextStyle(
                color: isDark ? Colors.white70 : Colors.green[800],
                fontSize: 14,
              ),
            ),
            const Spacer(),
            Divider(color: isDark ? Colors.white24 : Colors.green[200]),
            const SizedBox(height: 12),
            //Text('Versión: 1.0.0', style: TextStyle(color: isDark ? Colors.white70 : Colors.green[900], fontSize: 14)),
            const SizedBox(height: 4),
            //Text('Desarrollado por Luis Antonio de Jesús', style: TextStyle(color: isDark ? Colors.white : Colors.green[800], fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 4),
            Row(
              children: [
                //Icon(Icons.email, size: 16, color: isDark ? Colors.white70 : Colors.green[700]),
                const SizedBox(width: 6),
                //Text('langelesmuthe@gmail.com', style: TextStyle(color: isDark ? Colors.white70 : Colors.green[700], fontSize: 14)),
              ],
            ),
            const SizedBox(height: 8),
            //Text('© Derechos reservados 2025', style: TextStyle(color: isDark ? Colors.white38 : Colors.green[400], fontSize: 13)),
          ],
        ),
      ),
    );
  }
} 