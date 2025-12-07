import 'package:flutter/material.dart';
import '../../models/planta.dart';
import '../../models/note.dart';
import '../../data/operaciones.dart';
import 'perfil_planta.dart';
import 'dart:io'; // Added for File

class CatalogoPlantas extends StatefulWidget {
  final Note? usuario;
  const CatalogoPlantas({super.key, this.usuario});

  @override
  State<CatalogoPlantas> createState() => _CatalogoPlantasState();
}

class _CatalogoPlantasState extends State<CatalogoPlantas> {
  List<Planta> todasLasPlantas = [];
  List<Planta> plantasFiltradas = [];
  String? filtroTipo;
  String? filtroClima;
  String filtroNombre = '';
  bool isLoading = true;
  final TextEditingController _nombreController = TextEditingController();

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
      todasLasPlantas = lista;
      plantasFiltradas = lista;
      isLoading = false;
    });
  }

  void _filtrar() {
    setState(() {
      plantasFiltradas = todasLasPlantas.where((planta) {
        final coincideNombre =
            filtroNombre.isEmpty ||
            planta.nombre.toLowerCase().contains(filtroNombre.toLowerCase());
        final coincideTipo =
            filtroTipo == null ||
            filtroTipo == 'Todos' ||
            planta.tipo == filtroTipo;
        final coincideClima =
            filtroClima == null ||
            filtroClima == 'Todos' ||
            planta.clima == filtroClima;
        return coincideNombre && coincideTipo && coincideClima;
      }).toList();
    });
  }

  List<String> _tiposDisponibles() {
    final tipos = todasLasPlantas.map((p) => p.tipo).toSet().toList();
    tipos.sort();
    return ['Todos', ...tipos];
  }

  List<String> _climasDisponibles() {
    final climas = todasLasPlantas.map((p) => p.clima).toSet().toList();
    climas.sort();
    return ['Todos', ...climas];
  }

  Widget buildImagenPlanta(String? imagenPath) {
    if (imagenPath != null &&
        imagenPath.isNotEmpty &&
        File(imagenPath).existsSync()) {
      return SizedBox(
        width: 100,
        height: 80,
        child: Image.file(File(imagenPath), fit: BoxFit.cover),
      );
    } else {
      return SizedBox(
        width: 100,
        height: 80,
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
          'Catálogo de Plantas',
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
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _nombreController,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Buscar por nombre',
                      labelStyle: TextStyle(
                        color: isDark ? Colors.white70 : Colors.green[900],
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: isDark ? Colors.white : Colors.green[700],
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: isDark ? Colors.grey[850] : Colors.white,
                    ),
                    onChanged: (value) {
                      filtroNombre = value;
                      _filtrar();
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: filtroTipo ?? 'Todos',
                          decoration: InputDecoration(
                            labelText: 'Tipo',
                            labelStyle: TextStyle(
                              color: isDark
                                  ? Colors.white70
                                  : Colors.green[900],
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: isDark ? Colors.grey[850] : Colors.white,
                          ),
                          dropdownColor: isDark
                              ? Colors.grey[850]
                              : Colors.white,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black,
                          ),
                          items: _tiposDisponibles().map((tipo) {
                            return DropdownMenuItem<String>(
                              value: tipo,
                              child: Text(
                                tipo,
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            filtroTipo = value;
                            _filtrar();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: filtroClima ?? 'Todos',
                          decoration: InputDecoration(
                            labelText: 'Clima',
                            labelStyle: TextStyle(
                              color: isDark
                                  ? Colors.white70
                                  : Colors.green[900],
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: isDark ? Colors.grey[850] : Colors.white,
                          ),
                          dropdownColor: isDark
                              ? Colors.grey[850]
                              : Colors.white,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black,
                          ),
                          items: _climasDisponibles().map((clima) {
                            return DropdownMenuItem<String>(
                              value: clima,
                              child: Text(
                                clima,
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            filtroClima = value;
                            _filtrar();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: plantasFiltradas.isEmpty
                        ? Center(
                            child: Text(
                              'No hay plantas que coincidan con los filtros',
                              style: TextStyle(
                                color: isDark ? Colors.white70 : Colors.black,
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: plantasFiltradas.length,
                            separatorBuilder: (context, _) =>
                                const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              final planta = plantasFiltradas[index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PerfilPlanta(
                                        planta: planta,
                                        usuario: widget.usuario,
                                      ),
                                    ),
                                  );
                                },
                                child: _buildPlantaCard(planta, isDark),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPlantaCard(Planta planta, bool isDark) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black26
                : Colors.green.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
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
                      color: isDark ? Colors.white : Colors.green[800],
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Tipo: ${planta.tipo}',
                    style: TextStyle(
                      color: isDark ? Colors.green[200] : Colors.green[600],
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    'Clima: ${planta.clima}',
                    style: TextStyle(
                      color: isDark ? Colors.green[400] : Colors.green[400],
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    planta.descripcion,
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black87,
                      fontSize: 13,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
