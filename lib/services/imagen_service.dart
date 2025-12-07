import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;

class ImagenService {
  static final ImagenService _instance = ImagenService._internal();
  factory ImagenService() => _instance;
  ImagenService._internal();

  bool _pickerActivo = false;

  /// Obtiene una imagen desde la cámara o galería
  Future<String?> obtenerImagen({required ImageSource source}) async {
    if (_pickerActivo) return null;
    _pickerActivo = true;
    
    try {
      // Solicitar permisos
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          throw Exception('Permiso de cámara denegado');
        }
      } else {
        final status = await Permission.photos.request();
        if (!status.isGranted) {
          throw Exception('Permiso de galería denegado');
        }
      }

      // Seleccionar imagen
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source, imageQuality: 85);
      
      if (pickedFile != null) {
        return await _procesarImagen(pickedFile.path);
      }
      return null;
    } finally {
      _pickerActivo = false;
    }
  }

  /// Procesa y optimiza la imagen
  Future<String> _procesarImagen(String imagePath) async {
    final bytes = await File(imagePath).readAsBytes();
    img.Image? original = img.decodeImage(bytes);
    
    if (original != null) {
      // Redimensionar imagen
      img.Image resized = img.copyResize(original, width: 1024, height: 1024);
      final jpg = img.encodeJpg(resized, quality: 70);
      
      // Guardar imagen optimizada
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = 'imagen_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedImage = await File('${appDir.path}/$fileName').writeAsBytes(jpg);
      
      return savedImage.path;
    }
    
    throw Exception('Error al procesar la imagen');
  }

  /// Verifica si un archivo de imagen existe
  bool existeImagen(String? imagePath) {
    return imagePath != null && imagePath.isNotEmpty && File(imagePath).existsSync();
  }

  /// Elimina un archivo de imagen
  Future<bool> eliminarImagen(String? imagePath) async {
    try {
      if (existeImagen(imagePath)) {
        await File(imagePath!).delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
