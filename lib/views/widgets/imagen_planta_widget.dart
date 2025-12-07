import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/imagen_service.dart';

class ImagenPlantaWidget extends StatelessWidget {
  final String? imagenPath;
  final double width;
  final double height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const ImagenPlantaWidget({
    super.key,
    this.imagenPath,
    this.width = double.infinity,
    this.height = double.infinity,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;

    if (ImagenService().existeImagen(imagenPath)) {
      imageWidget = Image.file(
        File(imagenPath!),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return _buildDefaultImage();
        },
      );
    } else {
      imageWidget = _buildDefaultImage();
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _buildDefaultImage() {
    return SizedBox(
      width: width,
      height: height,
      child: Image.asset(
        "assets/images/logoanime.png",
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: width,
            height: height,
            color: Colors.grey[300],
            child: Icon(
              Icons.image_not_supported,
              color: Colors.grey[600],
              size: width != double.infinity ? width * 0.3 : 50,
            ),
          );
        },
      ),
    );
  }
}
