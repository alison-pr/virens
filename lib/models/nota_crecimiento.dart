class NotaCrecimiento {
  int? id;
  int plantaId;
  String texto;
  DateTime fecha;

  NotaCrecimiento({
    this.id,
    required this.plantaId,
    required this.texto,
    required this.fecha,
  });

  factory NotaCrecimiento.fromMap(Map<String, dynamic> map) {
    return NotaCrecimiento(
      id: map['id'],
      plantaId: map['plantaId'],
      texto: map['texto'],
      fecha: DateTime.parse(map['fecha']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plantaId': plantaId,
      'texto': texto,
      'fecha': fecha.toIso8601String(),
    };
  }
} 