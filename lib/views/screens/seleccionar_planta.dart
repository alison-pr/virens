import 'package:flutter/material.dart';
import '../../models/planta.dart';
import '../../models/note.dart';
import '../../data/operaciones.dart';
import 'perfil_planta.dart';
import 'dart:io';

class SeleccionarPlanta extends StatefulWidget {
  final Note? usuario;
  const SeleccionarPlanta({super.key, this.usuario});

  @override
  State<SeleccionarPlanta> createState() => _SeleccionarPlantaState();
}

class _SeleccionarPlantaState extends State<SeleccionarPlanta> {
  List<Planta> plantas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarPlantas();
  }

  Future<void> _cargarPlantas() async {
    if (widget.usuario?.id == null) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    final lista = await Operaciones.consultarPlantas(widget.usuario!.id!);
    setState(() {
      plantas = lista;
      isLoading = false;
    });
  }

  Widget buildImagenPlanta(String? imagenPath) {
    if (imagenPath != null &&
        imagenPath.isNotEmpty &&
        File(imagenPath).existsSync()) {
      return SizedBox(
        width: 60,
        height: 40,
        child: Image.file(File(imagenPath), fit: BoxFit.cover),
      );
    } else {
      return SizedBox(
        width: 60,
        height: 40,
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
          'Seleccionar Planta',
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
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : plantas.isEmpty
          ? Center(
              child: Text(
                'No hay plantas registradas',
                style: TextStyle(color: isDark ? Colors.white70 : Colors.black),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: plantas.length,
              separatorBuilder: (context, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final planta = plantas[index];
                return GestureDetector(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PerfilPlanta(
                          planta: planta,
                          editable: true,
                          onUpdate: _cargarPlantas,
                          usuario: widget.usuario,
                        ),
                      ),
                    );
                    _cargarPlantas();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[850] : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          // ignore: deprecated_member_use
                          color: isDark
                              ? Colors.black26
                              // ignore: deprecated_member_use
                              : Colors.green.withOpacity(0.10),
                          blurRadius: 8,
                          offset: const Offset(2, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: buildImagenPlanta(planta.imagen),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                planta.nombre,
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white
                                      : Colors.green[800],
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                'Tipo: ${planta.tipo} | Clima: ${planta.clima}',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.green[200]
                                      : Colors.green[600],
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
