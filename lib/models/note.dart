class Note {
  int? id;
  String usuario;
  String contrasena;
  String? imagen;
  String? correo;

  Note({
    this.id,
    required this.usuario,
    required this.contrasena,
    this.imagen,
    this.correo,
  });

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      usuario: map['usuario'],
      contrasena: map['contrasena'],
      imagen: map['imagen'],
      correo: map['correo'],
    );
  }

  Map<String, dynamic> toMap() {
    final map = {
      'usuario': usuario,
      'contrasena': contrasena,
      'imagen': imagen,
      'correo': correo,
    };
    if (id != null) {
      map['id'] = id?.toString();
    }
    return map;
  }
}
