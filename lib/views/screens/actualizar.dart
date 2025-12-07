import 'package:flutter/material.dart';
import '../../data/operaciones.dart';
import 'login.dart';
import '../../models/note.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class Actualizar extends StatefulWidget {
  final Note note;

  const Actualizar({super.key, required this.note});

  @override
  State<Actualizar> createState() => _ActualizarState();
}

class _ActualizarState extends State<Actualizar> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _usuarioController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;
  File? _imagenPerfil;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _pickerActivo = false;

  @override
  void initState() {
    super.initState();
    _usuarioController = TextEditingController(text: widget.note.usuario);
    _passwordController = TextEditingController(text: widget.note.contrasena);
    _confirmPasswordController = TextEditingController(
      text: widget.note.contrasena,
    );
    _imagenPerfil = widget.note.imagen != null && widget.note.imagen!.isNotEmpty
        ? File(widget.note.imagen!)
        : null;
  }

  @override
  void dispose() {
    _usuarioController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen() async {
    if (_pickerActivo) return;
    _pickerActivo = true;
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _imagenPerfil = File(pickedFile.path);
        });
      }
    } finally {
      _pickerActivo = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.green[50],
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
                      : Colors.green.withAlpha((0.2 * 255).toInt()),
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
                  GestureDetector(
                    onTap: _seleccionarImagen,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.green[100],
                      backgroundImage: _imagenPerfil != null
                          ? FileImage(_imagenPerfil!)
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
                  const SizedBox(height: 16),
                  Text(
                    "Actualizar cuenta",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInputField(
                    "Usuario",
                    Icons.people,
                    controller: _usuarioController,
                  ),
                  _buildPasswordField(
                    "Contraseña",
                    _passwordController,
                    _showPassword,
                    () {
                      setState(() => _showPassword = !_showPassword);
                    },
                  ),
                  _buildPasswordField(
                    "Confirmar contraseña",
                    _confirmPasswordController,
                    _showConfirmPassword,
                    () {
                      setState(
                        () => _showConfirmPassword = !_showConfirmPassword,
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[400],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        if (_passwordController.text !=
                            _confirmPasswordController.text) {
                          _mostrarAlertaContrasena();
                        } else {
                          Note usuarioActualizado = Note(
                            id: widget
                                .note
                                .id, // muy importante conservar el id
                            usuario: _usuarioController.text,
                            contrasena: _passwordController.text,
                            imagen: _imagenPerfil?.path,
                          );
                          await Operaciones.actualizar(usuarioActualizado);
                          if (!mounted) return;
                          // ignore: use_build_context_synchronously
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Datos actualizados"),
                              backgroundColor: Colors.green,
                            ),
                          );
                          Future.delayed(const Duration(seconds: 2), () {
                            if (mounted) {
                              Navigator.pushReplacement(
                                // ignore: use_build_context_synchronously
                                context,
                                MaterialPageRoute(builder: (_) => Login()),
                              );
                            }
                          });
                        }
                      }
                    },
                    child: const Text("Actualizar"),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => Login()),
                      );
                    },
                    child: Text(
                      "Volver al login",
                      style: TextStyle(color: Colors.green[700]),
                    ),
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
    IconData icon, {
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool isEmail = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Este campo es obligatorio';
          } else if (isEmail &&
              (!value.contains('@') || !value.contains('.'))) {
            return 'Ingresa un correo válido';
          } else {
            return null;
          }
        },
      ),
    );
  }

  Widget _buildPasswordField(
    String label,
    TextEditingController controller,
    bool isVisible,
    VoidCallback toggle,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        obscureText: !isVisible,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off),
            onPressed: toggle,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Este campo es obligatorio';
          }
          return null;
        },
      ),
    );
  }

  void _mostrarAlertaContrasena() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 8),
            Text("Error"),
          ],
        ),
        content: const Text("Las contraseñas no coinciden."),
        actions: [
          TextButton(
            child: const Text("Cerrar"),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
