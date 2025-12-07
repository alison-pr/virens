import 'package:flutter/material.dart';
import '../../models/planta.dart';
import '../../models/configuracion_notificacion.dart';
import '../../models/note.dart';
import '../../data/operaciones.dart';
import '../../services/notificacion_service.dart';
import 'configuracion_notificaciones.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;

class AnadirPlanta extends StatefulWidget {
  final Planta? planta;
  final Note? usuario;
  const AnadirPlanta({super.key, this.planta, this.usuario});

  @override
  State<AnadirPlanta> createState() => _AnadirPlantaState();
}

class _AnadirPlantaState extends State<AnadirPlanta> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _descripcionController;
  String? _imagenPath;
  bool _pickerActivo = false;

  // Tipos predefinidos
  final List<String> _tiposPlantas = ['Terrestre', 'Acuática', 'Aeroterrestre'];

  // Climas predefinidos
  final List<String> _climas = [
    'Tropical',
    'Subtropical',
    'Templado',
    'Frío',
    'Desértico',
    'Mediterráneo',
    'Húmedo',
    'Seco',
  ];

  String? _tipoSeleccionado;
  String? _climaSeleccionado;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(
      text: widget.planta?.nombre ?? '',
    );
    _descripcionController = TextEditingController(
      text: widget.planta?.descripcion ?? '',
    );
    _imagenPath = widget.planta?.imagen;

    // Inicializar valores seleccionados
    _tipoSeleccionado = widget.planta?.tipo;
    _climaSeleccionado = widget.planta?.clima;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen({required ImageSource source}) async {
    if (_pickerActivo) return;
    _pickerActivo = true;
    try {
      // Permisos
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          _mostrarMensaje('Permiso de cámara denegado');
          return;
        }
      } else {
        final status = await Permission.photos.request();
        if (!status.isGranted) {
          _mostrarMensaje('Permiso de galería denegado');
          return;
        }
      }
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        // Procesar imagen: reducir resolución y peso
        final bytes = await File(pickedFile.path).readAsBytes();
        img.Image? original = img.decodeImage(bytes);
        if (original != null) {
          // Redimensionar si es necesario
          img.Image resized = img.copyResize(
            original,
            width: 1024,
            height: 1024,
          );
          // Codificar JPEG con calidad 70
          final jpg = img.encodeJpg(resized, quality: 70);
          final appDir = await getApplicationDocumentsDirectory();
          final fileName =
              'planta_${DateTime.now().millisecondsSinceEpoch}.jpg';
          final savedImage = await File(
            '${appDir.path}/$fileName',
          ).writeAsBytes(jpg);
          setState(() {
            _imagenPath = savedImage.path;
          });
        }
      }
    } finally {
      _pickerActivo = false;
    }
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.planta != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.green[50],
      appBar: AppBar(
        backgroundColor: isDark ? Colors.grey[850] : Colors.white,
        elevation: 0,
        title: Text(
          esEdicion ? 'Editar Planta' : 'Añadir Planta',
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
          padding: const EdgeInsets.all(16.0),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[850] : Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black26
                      : Colors.green.withValues(alpha: 0.2),
                  blurRadius: 15,
                  offset: Offset(4, 4),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Imagen de la planta
                  GestureDetector(
                    onTap: () async {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: Icon(Icons.camera_alt),
                                title: Text('Tomar foto'),
                                onTap: () async {
                                  Navigator.pop(context);
                                  await _seleccionarImagen(
                                    source: ImageSource.camera,
                                  );
                                },
                              ),
                              ListTile(
                                leading: Icon(Icons.photo_library),
                                title: Text('Seleccionar de galería'),
                                onTap: () async {
                                  Navigator.pop(context);
                                  await _seleccionarImagen(
                                    source: ImageSource.gallery,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.green[100],
                      backgroundImage:
                          _imagenPath != null &&
                              _imagenPath!.isNotEmpty &&
                              File(_imagenPath!).existsSync()
                          ? FileImage(File(_imagenPath!))
                          : AssetImage("assets/images/logoanime.png")
                                as ImageProvider,
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.green[400],
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  _buildInputField(
                    'Nombre',
                    Icons.eco_outlined,
                    _nombreController,
                    isDark: isDark,
                  ),
                  _buildSimpleDropdownField(
                    'Tipo',
                    Icons.category_outlined,
                    _tipoSeleccionado,
                    _tiposPlantas,
                    (value) {
                      setState(() {
                        _tipoSeleccionado = value;
                      });
                    },
                    isDark: isDark,
                  ),
                  _buildSimpleDropdownField(
                    'Clima',
                    Icons.thermostat_outlined,
                    _climaSeleccionado,
                    _climas,
                    (value) {
                      setState(() {
                        _climaSeleccionado = value;
                      });
                    },
                    isDark: isDark,
                  ),
                  _buildInputField(
                    'Descripción',
                    Icons.description_outlined,
                    _descripcionController,
                    maxLines: 3,
                    isDark: isDark,
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[400],
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        if (widget.usuario?.id == null) {
                          _mostrarMensaje('Error: Usuario no válido');
                          return;
                        }

                        if (esEdicion) {
                          Planta plantaEditada = Planta(
                            id: widget.planta!.id,
                            nombre: _nombreController.text,
                            tipo: _tipoSeleccionado ?? '',
                            clima: _climaSeleccionado ?? '',
                            descripcion: _descripcionController.text,
                            imagen: _imagenPath,
                          );
                          await Operaciones.actualizarPlanta(
                            plantaEditada,
                            widget.usuario!.id!,
                          );
                          if (mounted) {
                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Planta actualizada correctamente',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                            // ignore: use_build_context_synchronously
                            Navigator.pop(context, true);
                          }
                        } else {
                          Planta nuevaPlanta = Planta(
                            nombre: _nombreController.text,
                            tipo: _tipoSeleccionado ?? '',
                            clima: _climaSeleccionado ?? '',
                            descripcion: _descripcionController.text,
                            imagen: _imagenPath,
                          );
                          await Operaciones.insertarPlanta(
                            nuevaPlanta,
                            widget.usuario!.id!,
                          );

                          // Obtener la planta recién insertada para tener el ID
                          final plantas = await Operaciones.consultarPlantas(
                            widget.usuario!.id!,
                          );
                          final plantaInsertada = plantas.last;

                          // Mostrar notificación de planta añadida
                          await NotificacionService.mostrarNotificacionPlantaAnadida(
                            plantaInsertada,
                          );

                          // Crear configuración de notificaciones por defecto
                          final config = ConfiguracionNotificacion(
                            plantaId: plantaInsertada.id!,
                          );
                          await Operaciones.insertarConfiguracionNotificacion(
                            config,
                          );

                          // Mostrar diálogo para configurar notificaciones
                          bool? configurarNotificaciones;
                          if (mounted) {
                            configurarNotificaciones = await showDialog<bool>(
                              // ignore: use_build_context_synchronously
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text('¡Planta añadida!'),
                                content: Text(
                                  '¿Quieres configurar recordatorios de riego para ${nuevaPlanta.nombre}?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Más tarde'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Configurar'),
                                  ),
                                ],
                              ),
                            );
                          }

                          if (mounted) {
                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Planta añadida correctamente'),
                                backgroundColor: Colors.green,
                              ),
                            );

                            // ignore: use_build_context_synchronously
                            Navigator.pop(context, true);

                            // Si el usuario quiere configurar notificaciones, navegar a la pantalla
                            if (configurarNotificaciones == true) {
                              Navigator.push(
                                // ignore: use_build_context_synchronously
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ConfiguracionNotificaciones(
                                        planta: plantaInsertada,
                                      ),
                                ),
                              );
                            }
                          }
                        }
                      }
                    },
                    child: Text(esEdicion ? 'Actualizar' : 'Guardar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(
    String label,
    IconData icon,
    TextEditingController controller, {
    int maxLines = 1,
    bool isDark = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: isDark ? Colors.white : null),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: isDark ? Colors.grey[800] : Colors.white,
          labelStyle: TextStyle(color: isDark ? Colors.white70 : null),
        ),
        style: TextStyle(color: isDark ? Colors.white : null),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Este campo es obligatorio';
          }
          return null;
        },
      ),
    );
  }

  // ignore: unused_element
  Widget _buildDropdownField(
    String label,
    IconData icon,
    String? selectedValue,
    List<String> options,
    Function(String?) onChanged, {
    bool isDark = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        value: selectedValue,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(
            icon,
            color: isDark ? Colors.white : Colors.grey[600],
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: isDark ? Colors.grey[800] : Colors.white,
          labelStyle: TextStyle(
            color: isDark ? Colors.white70 : Colors.grey[700],
          ),
        ),
        style: TextStyle(
          color: isDark ? Colors.white : Colors.black87,
          fontSize: 16,
        ),
        items: options.map((String option) {
          return DropdownMenuItem<String>(
            value: option,
            child: Text(
              option,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontSize: 16,
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Este campo es obligatorio';
          }
          return null;
        },
        dropdownColor: isDark ? Colors.grey[800] : Colors.white,
        icon: Icon(
          Icons.arrow_drop_down,
          color: isDark ? Colors.white70 : Colors.grey[600],
        ),
        menuMaxHeight: 200,
        isExpanded: true,
      ),
    );
  }

  Widget _buildSimpleDropdownField(
    String label,
    IconData icon,
    String? selectedValue,
    List<String> options,
    Function(String?) onChanged, {
    bool isDark = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[400]!),
              borderRadius: BorderRadius.circular(12),
              color: isDark ? Colors.grey[800] : Colors.white,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedValue,
                isExpanded: true,
                hint: Text(
                  'Seleccionar $label',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.grey[600],
                  ),
                ),
                items: options.map((String option) {
                  return DropdownMenuItem<String>(
                    value: option,
                    child: Text(
                      option,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 16,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: onChanged,
                dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: isDark ? Colors.white70 : Colors.grey[600],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
