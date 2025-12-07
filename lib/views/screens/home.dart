import 'package:flutter/material.dart';
import 'homepage.dart';
import 'login.dart';
import 'catalogo.dart';
import 'anadir_planta.dart';
import 'seleccionar_planta.dart';
import 'configuracion.dart';
import 'notas_crecimiento.dart';
import 'historial_notificaciones.dart';
import 'actualizar_perfil.dart';
import '../../models/note.dart';
import '../../controllers/usuario_controller.dart';
import 'dart:io';

final ValueNotifier<bool> darkModeNotifier = ValueNotifier(false);

class Home extends StatefulWidget {
  final Note? usuarioLogueado;
  const Home({super.key, this.usuarioLogueado});

  @override
  State<Home> createState() => HomeState();
}

class HomeState extends State<Home> {
  final _usuarioController = UsuarioController();
  // int valor_icono = 0;
  // List paginas = [Homepage(), login(), registrar()];

  void _mostrarConfirmacionCerrarSesion(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.logout, color: Colors.orange),
            SizedBox(width: 8),
            Text("Cerrar Sesión"),
          ],
        ),
        content: Text("¿Estás seguro de que deseas cerrar sesión?"),
        actions: [
          TextButton(
            child: Text("Cancelar"),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          TextButton(
            child: Text("Cerrar Sesión", style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      // Cerrar sesión en el controlador
      await _usuarioController.cerrarSesion();

      // ignore: use_build_context_synchronously
      Navigator.pushAndRemoveUntil(
        // ignore: use_build_context_synchronously
        context,
        MaterialPageRoute(builder: (context) => Login()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = widget.usuarioLogueado;
    return Scaffold(
      appBar: AppBar(title: Text("VIRENS")),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipOval(
                    child:
                        usuario != null &&
                            usuario.imagen != null &&
                            usuario.imagen!.isNotEmpty
                        ? Image.file(
                            File(usuario.imagen!),
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            "assets/images/logoanime.png",
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person, size: 16),
                      SizedBox(width: 4),
                      Text(
                        usuario?.usuario ?? "Invitado",
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.email, size: 16),
                      SizedBox(width: 4),
                      Text(
                        usuario?.correo ?? "Sin correo",
                        style: TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.home),
              title: Text("Inicio"),
              onTap: () {
                // ignore: use_build_context_synchronously
                Navigator.pop(context); // Solo cerrar el drawer
              },
            ),
            ListTile(
              leading: Icon(Icons.local_florist),
              title: Text("Catálogo"),
              onTap: () {
                // ignore: use_build_context_synchronously
                Navigator.pop(context); // Cerrar drawer primero
                // ignore: use_build_context_synchronously
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CatalogoPlantas(usuario: usuario),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.add_circle_outline),
              title: Text("Añadir Planta"),
              onTap: () {
                // ignore: use_build_context_synchronously
                Navigator.pop(context); // Cerrar drawer primero
                // ignore: use_build_context_synchronously
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AnadirPlanta(usuario: usuario),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.edit),
              title: Text("Perfil Planta"),
              onTap: () {
                // ignore: use_build_context_synchronously
                Navigator.pop(context); // Cerrar drawer primero
                // ignore: use_build_context_synchronously
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SeleccionarPlanta(usuario: usuario),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.note_alt),
              title: Text("Notas de Crecimiento"),
              onTap: () {
                // ignore: use_build_context_synchronously
                Navigator.pop(context); // Cerrar drawer primero
                // ignore: use_build_context_synchronously
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NotasCrecimiento(usuario: usuario),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.notifications_outlined),
              title: Text("Historial de Notificaciones"),
              onTap: () {
                // ignore: use_build_context_synchronously
                Navigator.pop(context); // Cerrar drawer primero
                // ignore: use_build_context_synchronously
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        HistorialNotificaciones(usuario: usuario),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.person),
              title: Text("Mi Perfil"),
              onTap: () async {
                // ignore: use_build_context_synchronously
                Navigator.pop(context); // Cerrar drawer primero
                // ignore: use_build_context_synchronously
                final resultado = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ActualizarPerfil(usuario: usuario!),
                  ),
                );
                // Actualizar el estado si se actualizó el perfil
                if (resultado != null && mounted) {
                  setState(() {
                    // El usuario se actualiza automáticamente en el controlador
                  });
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text("Configuración"),
              onTap: () {
                // ignore: use_build_context_synchronously
                Navigator.pop(context); // Cerrar drawer primero
                // ignore: use_build_context_synchronously
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        Configuracion(darkModeNotifier: darkModeNotifier),
                  ),
                );
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.exit_to_app),
              title: Text("Cerrar sesión"),
              onTap: () {
                _mostrarConfirmacionCerrarSesion(context);
              },
            ),
          ],
        ),
      ),
      body: Homepage(usuario: usuario),
    );
  }
}
