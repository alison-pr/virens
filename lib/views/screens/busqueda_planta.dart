import 'package:flutter/material.dart';
import '../../models/planta.dart';
import '../../models/note.dart';
import '../../data/operaciones.dart';

class BusquedaPlanta extends StatefulWidget {
  final Note? usuario;

  const BusquedaPlanta({super.key, this.usuario});

  @override
  State<BusquedaPlanta> createState() => _BusquedaPlantaState();
}

class _BusquedaPlantaState extends State<BusquedaPlanta> {
  final TextEditingController _searchController = TextEditingController();
  List<Planta> resultados = [];
  List<Planta> todasLasPlantas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarPlantas();
  }

  Future<void> _cargarPlantas() async {
    if (widget.usuario?.id != null) {
      final lista = await Operaciones.consultarPlantas(widget.usuario!.id!);
      setState(() {
        todasLasPlantas = lista;
        resultados = lista;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _buscar(String query) {
    setState(() {
      resultados = todasLasPlantas
          .where(
            (planta) =>
                planta.nombre.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Buscar Planta',
          style: TextStyle(
            color: Colors.green[800],
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.green[700]),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: 'Buscar',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: _buscar,
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: resultados.isEmpty && _searchController.text.isEmpty
                        ? Center(child: Text('Busca una planta por su nombre'))
                        : resultados.isEmpty
                        ? Center(child: Text('No se encontraron resultados'))
                        : ListView.separated(
                            itemCount: resultados.length,
                            separatorBuilder: (context, _) => Divider(),
                            itemBuilder: (context, index) {
                              final planta = resultados[index];
                              return ListTile(
                                leading:
                                    planta.imagen != null &&
                                        planta.imagen!.isNotEmpty
                                    ? Image.asset(
                                        planta.imagen!,
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.cover,
                                      )
                                    : Icon(
                                        Icons.local_florist,
                                        color: Colors.green[700],
                                      ),
                                title: Text(planta.nombre),
                                subtitle: Text(planta.tipo),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
