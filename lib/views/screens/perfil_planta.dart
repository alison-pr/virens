import 'package:flutter/material.dart';
import '../../models/planta.dart';
import '../../models/note.dart';
import '../../data/operaciones.dart';
import 'anadir_planta.dart';
import 'configuracion_notificaciones.dart';
import 'dart:io';

class PerfilPlanta extends StatefulWidget {
  final Planta planta;
  final bool editable;
  final VoidCallback? onUpdate;
  final Note? usuario;
  const PerfilPlanta({
    super.key,
    required this.planta,
    this.editable = false,
    this.onUpdate,
    this.usuario,
  });

  @override
  State<PerfilPlanta> createState() => _PerfilPlantaState();
}

class _PerfilPlantaState extends State<PerfilPlanta> {
  void _mostrarConfirmacionEliminar(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 8),
            Text("Eliminar Planta"),
          ],
        ),
        content: Text("¿Estás seguro de que deseas eliminar esta planta?"),
        actions: [
          TextButton(
            child: Text("Cancelar"),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          TextButton(
            child: Text("Eliminar", style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (confirm == true && widget.usuario?.id != null) {
      await Operaciones.eliminarPlanta(widget.planta.id!, widget.usuario!.id!);
      if (widget.onUpdate != null) widget.onUpdate!();
      if (mounted) {
        // ignore: use_build_context_synchronously
        Navigator.pop(context);
      }
    }
  }

  void _editarPlanta(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AnadirPlanta(planta: widget.planta, usuario: widget.usuario),
      ),
    );
    if (result == true && widget.onUpdate != null) {
      widget.onUpdate!();
      if (mounted) {
        // ignore: use_build_context_synchronously
        Navigator.pop(context);
      }
    }
  }

  Widget buildImagenPlanta(String? imagenPath) {
    if (imagenPath != null &&
        imagenPath.isNotEmpty &&
        File(imagenPath).existsSync()) {
      return SizedBox(
        width: 220,
        height: 140,
        child: Image.file(File(imagenPath), fit: BoxFit.cover),
      );
    } else {
      return SizedBox(
        width: 220,
        height: 140,
        child: Image.asset("assets/images/logoanime.png", fit: BoxFit.cover),
      );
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
          widget.planta.nombre,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.green[800],
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.green[700],
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[850] : Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black26
                      : Colors.green.withValues(alpha: 0.15),
                  blurRadius: 15,
                  offset: Offset(4, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: buildImagenPlanta(widget.planta.imagen),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.planta.nombre,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.green[800],
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Chip(
                      label: Text('Tipo: ${widget.planta.tipo}'),
                      backgroundColor: isDark
                          ? Colors.green[900]
                          : Colors.green[100],
                      labelStyle: TextStyle(
                        color: isDark ? Colors.white : Colors.green[800],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Chip(
                      label: Text('Clima: ${widget.planta.clima}'),
                      backgroundColor: isDark
                          ? Colors.green[800]
                          : Colors.green[50],
                      labelStyle: TextStyle(
                        color: isDark ? Colors.white : Colors.green[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Descripción',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.green[800],
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.planta.descripcion,
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black87,
                    fontSize: 15,
                  ),
                  textAlign: TextAlign.left,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  icon: Icon(Icons.notifications_outlined, color: Colors.white),
                  label: Text('Configurar Recordatorios'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[400],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ConfiguracionNotificaciones(planta: widget.planta),
                      ),
                    );
                  },
                ),
                if (widget.editable) ...[
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        icon: Icon(Icons.edit, color: Colors.white),
                        label: Text('Editar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[400],
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _editarPlanta(context),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        icon: Icon(Icons.delete, color: Colors.white),
                        label: Text('Eliminar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[400],
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _mostrarConfirmacionEliminar(context),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
