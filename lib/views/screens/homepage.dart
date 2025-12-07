import 'package:flutter/material.dart';
import 'busqueda_planta.dart';
import 'anadir_planta.dart';
import '../../models/planta.dart';
import '../../models/note.dart';
import '../../controllers/planta_controller.dart';
import '../../services/imagen_service.dart';
import '../../services/clima_service.dart';
import '../widgets/imagen_planta_widget.dart';
import '../widgets/loading_widget.dart';
import 'package:image_picker/image_picker.dart';

class Homepage extends StatefulWidget {
  final Note? usuario;
  const Homepage({super.key, this.usuario});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  List<Planta> plantas = [];
  bool isLoading = true;

  final _plantaController = PlantaController();
  final _imagenService = ImagenService();

  // ⭐ Clima
  final climaService = ClimaService();
  Map<String, dynamic>? clima;

  @override
  void initState() {
    super.initState();
    _cargarPlantas();
    _cargarClima();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cargarPlantas();
  }

  Future<void> _cargarClima() async {
    final data = await climaService.getClima(19.4326, -99.1332);
    setState(() {
      clima = data;
    });
  }

  Future<void> _cargarPlantas() async {
    if (widget.usuario?.id == null) {
      setState(() => isLoading = false);
      return;
    }

    setState(() => isLoading = true);

    try {
      final lista = await _plantaController.obtenerPlantasDelUsuario(
        widget.usuario!.id!,
      );
      setState(() {
        plantas = lista;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      _mostrarMensaje('Error al cargar plantas: $e');
    }
  }

  Future<void> _irAAniadirPlanta() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AnadirPlanta(usuario: widget.usuario),
      ),
    );
    if (result == true) _cargarPlantas();
  }

  Future<String?> _obtenerImagen({required ImageSource source}) async {
    try {
      return await _imagenService.obtenerImagen(source: source);
    } catch (e) {
      _mostrarMensaje(e.toString());
      return null;
    }
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  // ⭐ Widget del Clima (ARREGLADO)
  Widget _buildClimaWidget() {
    if (clima == null) return SizedBox();

    final temp = clima!["current_weather"]["temperature"];
    final codigo = clima!["current_weather"]["weathercode"];

    IconData icono = Icons.wb_sunny;
    if (codigo >= 45 && codigo <= 48) icono = Icons.cloud;
    if (codigo >= 51 && codigo <= 67) icono = Icons.water_drop;
    if (codigo >= 80 && codigo <= 82) icono = Icons.cloud_queue;
    if (codigo >= 95) icono = Icons.thunderstorm;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icono, size: 40, color: Colors.green[800]),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Clima actual",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[900],
                ),
              ),
              Text("$temp°C", style: const TextStyle(fontSize: 15)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[900]
          : Colors.green[50],

      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[850]
            : Colors.white,
        elevation: 0,
        title: Text(
          'Plantas',
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.green[800],
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        iconTheme: IconThemeData(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : Colors.green[700],
        ),
      ),

      body: Column(
        children: [
          // ⭐ Carrusel + clima dentro de un Expanded
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: isLoading
                      ? const LoadingWidget(mensaje: 'Cargando plantas...')
                      : plantas.isEmpty
                      ? const EmptyStateWidget(
                          titulo: 'No hay plantas registradas',
                          subtitulo: 'Añade tu primera planta para comenzar',
                          icono: Icons.local_florist,
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: PageView.builder(
                            itemCount: plantas.length,
                            controller: PageController(viewportFraction: 0.82),
                            itemBuilder: (context, index) {
                              return _buildCarruselCard(plantas[index]);
                            },
                          ),
                        ),
                ),

                // ⭐ Ahora SÍ, clima debajo del carrusel
                _buildClimaWidget(),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green[400],
        foregroundColor: Colors.white,
        onPressed: () async {
          showModalBottomSheet(
            context: context,
            builder: (context) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: Icon(Icons.add),
                    title: Text('Añadir Planta'),
                    onTap: () {
                      Navigator.pop(context);
                      _irAAniadirPlanta();
                    },
                  ),
                ],
              ),
            ),
          );
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, size: 32),
      ),
    );
  }

  // ⭐ Card corregida (SIN BLOQUE BLANCO)
  Widget _buildCarruselCard(Planta planta) {
    final temp = clima?["current_weather"]?["temperature"];
    final codigo = clima?["current_weather"]?["weathercode"];

    IconData icono = Icons.wb_sunny;
    if (codigo != null) {
      if (codigo >= 45 && codigo <= 48) icono = Icons.cloud;
      if (codigo >= 51 && codigo <= 67) icono = Icons.water_drop;
      if (codigo >= 80 && codigo <= 82) icono = Icons.cloud_queue;
      if (codigo >= 95) icono = Icons.thunderstorm;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 200,
              width: double.infinity,
              child: ImagenPlantaWidget(
                imagenPath: planta.imagen,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            planta.nombre,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.green[900],
            ),
          ),

          if (temp != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icono, size: 22, color: Colors.green[700]),
                  const SizedBox(width: 8),
                  Text(
                    "$temp°C",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.green[800],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
