class Planta {
  int? id;
  String nombre;
  String tipo;
  String clima;
  String descripcion;
  String? imagen;
  int? usuarioId;

  Planta({
    this.id,
    required this.nombre,
    required this.tipo,
    required this.clima,
    required this.descripcion,
    this.imagen,
    this.usuarioId,
  });

  factory Planta.fromMap(Map<String, dynamic> map) {
    return Planta(
      id: map['id'],
      nombre: map['nombre'],
      tipo: map['tipo'],
      clima: map['clima'],
      descripcion: map['descripcion'],
      imagen: map['imagen'],
      usuarioId: map['usuario_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'tipo': tipo,
      'clima': clima,
      'descripcion': descripcion,
      'imagen': imagen,
      'usuario_id': usuarioId,
    };
  }
}
