import 'package:flutter/material.dart';

class LoadingWidget extends StatelessWidget {
  final String? mensaje;
  final double? size;

  const LoadingWidget({
    super.key,
    this.mensaje,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: size ?? 50,
            height: size ?? 50,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).primaryColor,
              ),
            ),
          ),
          if (mensaje != null) ...[
            const SizedBox(height: 16),
            Text(
              mensaje!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                // ignore: deprecated_member_use
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class EmptyStateWidget extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  final IconData? icono;
  final VoidCallback? onAction;
  final String? textoBoton;

  const EmptyStateWidget({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.icono,
    this.onAction,
    this.textoBoton,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icono != null)
              Icon(
                icono,
                size: 80,
                // ignore: deprecated_member_use
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.3),
              ),
            const SizedBox(height: 16),
            Text(
              titulo,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                // ignore: deprecated_member_use
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitulo != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitulo!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  // ignore: deprecated_member_use
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.5),
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onAction != null && textoBoton != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                child: Text(textoBoton!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
