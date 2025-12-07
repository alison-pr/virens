import 'package:flutter/material.dart';
import 'login.dart';
import 'home.dart';
import '../../controllers/usuario_controller.dart';

class Inicio extends StatefulWidget {
  const Inicio({super.key});

  @override
  State<Inicio> createState() => InicioState();
}

class InicioState extends State<Inicio> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  final _usuarioController = UsuarioController();

  @override
  void initState() {
    super.initState();

    // Control de animación
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);

    // Inicializar controlador y verificar sesión
    _inicializarYVerificarSesion();
  }

  Future<void> _inicializarYVerificarSesion() async {
    try {
      // Inicializar el controlador de usuario
      await _usuarioController.inicializar();
      
      // Esperar un poco para mostrar la pantalla de carga
      await Future.delayed(Duration(seconds: 3));
      
      if (mounted) {
        // Verificar si hay un usuario logueado
        if (_usuarioController.estaLogueado()) {
          // Navegar directamente a Home si ya está logueado
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => Home(usuarioLogueado: _usuarioController.usuarioActual!),
            ),
          );
        } else {
          // Navegar a Login si no hay sesión
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Login()),
          );
        }
      }
    } catch (e) {
      // En caso de error, navegar a Login
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Login()),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose(); // Limpieza
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50], // Suave tono verde
      body: Center(
        child: Container(
          width: 300,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.green.withAlpha((0.3 * 255).toInt()),
                blurRadius: 20.0,
                offset: Offset(5, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: _fadeAnimation,
                child: Image.asset(
                  'assets/images/LogoAplicacion.jpg',
                  width: 150,
                  height: 150,
                ),
              ),
              SizedBox(height: 20),
              Text(
                "Bienvenido a Virens",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontFamily: "Roboto",
                  fontWeight: FontWeight.bold,
                  color: Colors.green[800],
                ),
              ),
              SizedBox(height: 10),
              Text(
                "Cargando la mejor naturaleza...",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.green[600],
                ),
              ),
              SizedBox(height: 30),
              LinearProgressIndicator(
                minHeight: 8.0,
                backgroundColor: Colors.green[100],
                valueColor: AlwaysStoppedAnimation<Color>(Colors.green[400]!),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

