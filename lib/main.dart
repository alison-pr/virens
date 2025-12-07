import 'package:flutter/material.dart';
import 'package:flutter_application_1/views/screens/inicio.dart';
import 'package:flutter_application_1/views/screens/home.dart';
import 'package:flutter_application_1/services/notificacion_service.dart';
import 'package:flutter_application_1/services/trabajo_background.dart';
import 'package:flutter_application_1/controllers/usuario_controller.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar el controlador de usuario
  final usuarioController = UsuarioController();
  await usuarioController.inicializar();
  
  // Inicializar el servicio de notificaciones
  await NotificacionService.initialize();
  
  // Inicializar WorkManager para trabajo en segundo plano
  await iniciarWorkManager();
  
  // Verificar y reprogramar notificaciones al iniciar la app
  await NotificacionService.verificarYReprogramarNotificaciones();
  
  runApp(AppWithTheme());
}

class AppWithTheme extends StatelessWidget {
  const AppWithTheme({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkModeNotifier,
      builder: (context, darkMode, _) {
        return MaterialApp(
          home: Inicio(),
          debugShowCheckedModeBanner: false,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
        );
      },
    );
  }
}
