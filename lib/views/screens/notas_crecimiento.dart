import 'package:flutter/material.dart';
import '../../models/nota_crecimiento.dart';
import '../../models/planta.dart';
import '../../models/note.dart';
import '../../data/operaciones.dart';

class NotasCrecimiento extends StatefulWidget {
  final Note? usuario;

  const NotasCrecimiento({super.key, this.usuario});

  @override
  State<NotasCrecimiento> createState() => _NotasCrecimientoState();
}

class _NotasCrecimientoState extends State<NotasCrecimiento> {
  List<NotaCrecimiento> notas = [];
  Map<int, Planta> plantasPorId = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarNotasYPlantas();
  }

  Future<void> _cargarNotasYPlantas() async {
    final todasNotas = await Operaciones.obtenerTodasNotasCrecimiento();
    List<Planta> todasPlantas = [];
    if (widget.usuario?.id != null) {
      todasPlantas = await Operaciones.consultarPlantas(widget.usuario!.id!);
    }
    setState(() {
      notas = todasNotas;
      plantasPorId = {for (var p in todasPlantas) p.id!: p};
      isLoading = false;
    });
  }

  void _agregarNota() async {
    final result = await showDialog<NotaCrecimiento>(
      context: context,
      builder: (context) =>
          DialogNotaCrecimiento(plantas: plantasPorId.values.toList()),
    );
    if (result != null) {
      await Operaciones.insertarNotaCrecimiento(result);
      _cargarNotasYPlantas();
    }
  }

  void _editarNota(NotaCrecimiento nota) async {
    final result = await showDialog<NotaCrecimiento>(
      context: context,
      builder: (context) => DialogNotaCrecimiento(
        plantas: plantasPorId.values.toList(),
        nota: nota,
      ),
    );
    if (result != null) {
      await Operaciones.actualizarNotaCrecimiento(result);
      _cargarNotasYPlantas();
    }
  }

  void _eliminarNota(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 8),
            Text("Eliminar Nota"),
          ],
        ),
        content: Text("¿Eliminar esta nota de crecimiento?"),
        actions: [
          TextButton(
            child: Text("Cancelar"),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: Text("Eliminar", style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await Operaciones.eliminarNotaCrecimiento(id);
      _cargarNotasYPlantas();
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
          'Notas de Crecimiento',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.green[800],
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.green[700],
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.add,
              color: isDark ? Colors.white : Colors.green[700],
            ),
            onPressed: _agregarNota,
            tooltip: 'Agregar nota',
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : notas.isEmpty
          ? Center(
              child: Text(
                'No hay notas registradas',
                style: TextStyle(color: isDark ? Colors.white70 : Colors.black),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: notas.length,
              separatorBuilder: (context, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final nota = notas[index];
                final planta = plantasPorId[nota.plantaId];
                return Container(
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.spa,
                        color: isDark ? Colors.green[200] : Colors.green[700],
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              planta?.nombre ?? 'Planta',
                              style: TextStyle(
                                color: isDark
                                    ? Colors.white
                                    : Colors.green[800],
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              nota.texto,
                              style: TextStyle(
                                color: isDark ? Colors.white70 : Colors.black87,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              _formatoFecha(nota.fecha),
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
                      IconButton(
                        icon: Icon(
                          Icons.edit,
                          color: isDark ? Colors.green[200] : Colors.green[700],
                        ),
                        onPressed: () => _editarNota(nota),
                        tooltip: 'Editar',
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red[400]),
                        onPressed: () => _eliminarNota(nota.id!),
                        tooltip: 'Eliminar',
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  String _formatoFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
  }
}

class DialogNotaCrecimiento extends StatefulWidget {
  final List<Planta> plantas;
  final NotaCrecimiento? nota;
  const DialogNotaCrecimiento({super.key, required this.plantas, this.nota});

  @override
  State<DialogNotaCrecimiento> createState() => _DialogNotaCrecimientoState();
}

class _DialogNotaCrecimientoState extends State<DialogNotaCrecimiento> {
  late TextEditingController _textoController;
  late Planta _plantaSeleccionada;
  late DateTime _fecha;

  @override
  void initState() {
    super.initState();
    _textoController = TextEditingController(text: widget.nota?.texto ?? '');
    _plantaSeleccionada = widget.nota != null
        ? widget.plantas.firstWhere((p) => p.id == widget.nota!.plantaId)
        : widget.plantas.first;
    _fecha = widget.nota?.fecha ?? DateTime.now();
  }

  @override
  void dispose() {
    _textoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AlertDialog(
      backgroundColor: isDark ? Colors.grey[850] : Colors.white,
      title: Text(
        widget.nota == null ? 'Agregar Nota' : 'Editar Nota',
        style: TextStyle(color: isDark ? Colors.white : Colors.green[800]),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<Planta>(
              value: _plantaSeleccionada,
              decoration: InputDecoration(
                labelText: 'Planta',
                labelStyle: TextStyle(
                  color: isDark ? Colors.white70 : Colors.green[900],
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: isDark ? Colors.grey[800] : Colors.white,
              ),
              dropdownColor: isDark ? Colors.grey[800] : Colors.white,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              items: widget.plantas.map((planta) {
                return DropdownMenuItem<Planta>(
                  value: planta,
                  child: Text(
                    planta.nombre,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (planta) {
                if (planta != null) {
                  setState(() => _plantaSeleccionada = planta);
                }
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _textoController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Nota',
                labelStyle: TextStyle(
                  color: isDark ? Colors.white70 : Colors.green[900],
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: isDark ? Colors.grey[800] : Colors.white,
              ),
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: isDark ? Colors.white : Colors.green[700],
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Fecha:',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.green[800],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatoFecha(_fecha),
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.green[800],
                  ),
                ),
                Spacer(),
                TextButton(
                  child: Text(
                    'Cambiar',
                    style: TextStyle(
                      color: isDark ? Colors.green[200] : Colors.green[700],
                    ),
                  ),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _fecha,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                      builder: (context, child) => Theme(
                        data: isDark ? ThemeData.dark() : ThemeData.light(),
                        child: child!,
                      ),
                    );
                    if (picked != null) setState(() => _fecha = picked);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          child: Text(
            'Cancelar',
            style: TextStyle(
              color: isDark ? Colors.white70 : Colors.green[700],
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green[400],
            foregroundColor: Colors.white,
          ),
          child: Text(widget.nota == null ? 'Agregar' : 'Guardar'),
          onPressed: () {
            if (_textoController.text.trim().isEmpty) return;
            final nota = NotaCrecimiento(
              id: widget.nota?.id,
              plantaId: _plantaSeleccionada.id!,
              texto: _textoController.text.trim(),
              fecha: _fecha,
            );
            Navigator.pop(context, nota);
          },
        ),
      ],
    );
  }

  String _formatoFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
  }
}
