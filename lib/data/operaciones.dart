import 'package:flutter_application_1/models/note.dart';
import 'package:flutter_application_1/models/planta.dart';
import 'package:flutter_application_1/models/nota_crecimiento.dart';
import 'package:flutter_application_1/models/configuracion_notificacion.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class Operaciones {
  static Future<Database> _abrirBD() async {
    final db = await openDatabase(
      join(await getDatabasesPath(), 'appDB.db'),
      version: 4, // Incrementar versión para agregar correo a usuarios
      onCreate: (db, version) async {
        await db.execute(
          "CREATE TABLE IF NOT EXISTS usuarios(id INTEGER PRIMARY KEY, usuario TEXT, contrasena TEXT, imagen TEXT, correo TEXT);",
        );
        await db.execute(
          "CREATE TABLE IF NOT EXISTS plantas(id INTEGER PRIMARY KEY, nombre TEXT, tipo TEXT, clima TEXT, descripcion TEXT, imagen TEXT, usuario_id INTEGER, FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE);",
        );
        await db.execute(
          "CREATE TABLE IF NOT EXISTS notas_crecimiento(id INTEGER PRIMARY KEY, plantaId INTEGER, texto TEXT, fecha TEXT);",
        );
        // Nuevas tablas para notificaciones
        await _crearTablasNotificaciones(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _crearTablasNotificaciones(db);
        }
        if (oldVersion < 3) {
          // Agregar columna usuario_id a la tabla plantas si no existe
          await db
              .execute("ALTER TABLE plantas ADD COLUMN usuario_id INTEGER;")
              .catchError((_) {});
        }
        if (oldVersion < 4) {
          // Agregar columna correo a la tabla usuarios si no existe
          await db
              .execute("ALTER TABLE usuarios ADD COLUMN correo TEXT;")
              .catchError((_) {});
        }
      },
    );
    // Migración: agregar columna imagen si no existe
    await db
        .execute("ALTER TABLE usuarios ADD COLUMN imagen TEXT;")
        .catchError((_) {});
    await db.execute(
      "CREATE TABLE IF NOT EXISTS plantas(id INTEGER PRIMARY KEY, nombre TEXT, tipo TEXT, clima TEXT, descripcion TEXT, imagen TEXT);",
    );
    await db.execute(
      "CREATE TABLE IF NOT EXISTS notas_crecimiento(id INTEGER PRIMARY KEY, plantaId INTEGER, texto TEXT, fecha TEXT);",
    );
    return db;
  }

  static Future<void> _crearTablasNotificaciones(Database db) async {
    await db.execute("""
    CREATE TABLE IF NOT EXISTS configuracion_notificaciones(
      id INTEGER PRIMARY KEY,
      planta_id INTEGER,
      notificaciones_activas INTEGER,
      frecuencia_horas INTEGER,
      hora INTEGER,
      minuto INTEGER,
      estilo_mensaje TEXT,
      ultima_notificacion INTEGER,
      permitir_posponer INTEGER,
      notification_id INTEGER,
      FOREIGN KEY (planta_id) REFERENCES plantas (id) ON DELETE CASCADE
    );
  """);

    await db.execute("""
    CREATE TABLE IF NOT EXISTS historial_notificaciones(
      id INTEGER PRIMARY KEY,
      planta_id INTEGER,
      fecha_envio INTEGER,
      mensaje TEXT,
      tipo_notificacion TEXT,
      completada INTEGER,
      fecha_completada INTEGER,
      FOREIGN KEY (planta_id) REFERENCES plantas (id) ON DELETE CASCADE
    );
  """);
  }

  // USUARIOS
  static Future<void> insertar(Note note) async {
    Database database = await _abrirBD();
    await database.insert('usuarios', note.toMap());
  }

  static Future<void> eliminar(Note note) async {
    Database database = await _abrirBD();
    await database.delete('usuarios', where: 'id = ?', whereArgs: [note.id]);
  }

  static Future<void> actualizar(Note note) async {
    Database database = await _abrirBD();
    await database.update(
      'usuarios',
      note.toMap(),
      where: 'id =?',
      whereArgs: [note.id],
    );
  }

  static Future<List<Note>> consulta() async {
    Database database = await _abrirBD();
    final List<Map<String, dynamic>> notasMap = await database.query(
      'usuarios',
    );
    return List.generate(
      notasMap.length,
      (index) => Note(
        id: notasMap[index]['id'],
        usuario: notasMap[index]['usuario'],
        contrasena: notasMap[index]['contrasena'],
        imagen: notasMap[index]['imagen'],
        correo: notasMap[index]['correo'],
      ),
    );
  }

  // PLANTAS
  static Future<void> insertarPlanta(Planta planta, int usuarioId) async {
    Database database = await _abrirBD();
    final plantaMap = planta.toMap();
    plantaMap['usuario_id'] = usuarioId;
    await database.insert('plantas', plantaMap);
  }

  static Future<List<Planta>> consultarPlantas(int usuarioId) async {
    Database database = await _abrirBD();
    final List<Map<String, dynamic>> plantasMap = await database.query(
      'plantas',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
    );
    return List.generate(
      plantasMap.length,
      (index) => Planta.fromMap(plantasMap[index]),
    );
  }

  static Future<void> eliminarPlanta(int id, int usuarioId) async {
    Database database = await _abrirBD();
    await database.delete(
      'plantas',
      where: 'id = ? AND usuario_id = ?',
      whereArgs: [id, usuarioId],
    );
  }

  static Future<void> actualizarPlanta(Planta planta, int usuarioId) async {
    Database database = await _abrirBD();
    final plantaMap = planta.toMap();
    plantaMap['usuario_id'] = usuarioId;
    await database.update(
      'plantas',
      plantaMap,
      where: 'id = ? AND usuario_id = ?',
      whereArgs: [planta.id, usuarioId],
    );
  }

  // NOTAS DE CRECIMIENTO
  static Future<void> insertarNotaCrecimiento(NotaCrecimiento nota) async {
    Database database = await _abrirBD();
    await database.insert('notas_crecimiento', nota.toMap());
  }

  static Future<List<NotaCrecimiento>> obtenerNotasCrecimientoPorPlanta(
    int plantaId,
  ) async {
    Database database = await _abrirBD();
    final List<Map<String, dynamic>> notasMap = await database.query(
      'notas_crecimiento',
      where: 'plantaId = ?',
      whereArgs: [plantaId],
      orderBy: 'fecha DESC',
    );
    return List.generate(
      notasMap.length,
      (index) => NotaCrecimiento.fromMap(notasMap[index]),
    );
  }

  static Future<List<NotaCrecimiento>> obtenerTodasNotasCrecimiento() async {
    Database database = await _abrirBD();
    final List<Map<String, dynamic>> notasMap = await database.query(
      'notas_crecimiento',
      orderBy: 'fecha DESC',
    );
    return List.generate(
      notasMap.length,
      (index) => NotaCrecimiento.fromMap(notasMap[index]),
    );
  }

  static Future<void> eliminarNotaCrecimiento(int id) async {
    Database database = await _abrirBD();
    await database.delete(
      'notas_crecimiento',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> actualizarNotaCrecimiento(NotaCrecimiento nota) async {
    Database database = await _abrirBD();
    await database.update(
      'notas_crecimiento',
      nota.toMap(),
      where: 'id = ?',
      whereArgs: [nota.id],
    );
  }

  // CONFIGURACIÓN DE NOTIFICACIONES
  static Future<void> insertarConfiguracionNotificacion(
    ConfiguracionNotificacion config,
  ) async {
    Database database = await _abrirBD();
    await database.insert('configuracion_notificaciones', config.toMap());
  }

  static Future<ConfiguracionNotificacion?> obtenerConfiguracionNotificacion(
    int plantaId,
  ) async {
    Database database = await _abrirBD();
    final List<Map<String, dynamic>> result = await database.query(
      'configuracion_notificaciones',
      where: 'planta_id = ?',
      whereArgs: [plantaId],
    );
    if (result.isNotEmpty) {
      return ConfiguracionNotificacion.fromMap(result.first);
    }
    return null;
  }

  static Future<void> actualizarConfiguracionNotificacion(
    ConfiguracionNotificacion config,
  ) async {
    Database database = await _abrirBD();
    await database.update(
      'configuracion_notificaciones',
      config.toMap(),
      where: 'id = ?',
      whereArgs: [config.id],
    );
  }

  static Future<void> eliminarConfiguracionNotificacion(int plantaId) async {
    Database database = await _abrirBD();
    await database.delete(
      'configuracion_notificaciones',
      where: 'planta_id = ?',
      whereArgs: [plantaId],
    );
  }

  static Future<List<ConfiguracionNotificacion>>
  obtenerTodasConfiguracionesNotificaciones() async {
    Database database = await _abrirBD();
    final List<Map<String, dynamic>> result = await database.query(
      'configuracion_notificaciones',
    );
    return List.generate(
      result.length,
      (index) => ConfiguracionNotificacion.fromMap(result[index]),
    );
  }

  // HISTORIAL DE NOTIFICACIONES
  static Future<void> insertarHistorialNotificacion(
    HistorialNotificacion historial,
  ) async {
    Database database = await _abrirBD();
    await database.insert('historial_notificaciones', historial.toMap());
  }

  static Future<List<HistorialNotificacion>>
  obtenerHistorialNotificacionesPorPlanta(int plantaId) async {
    Database database = await _abrirBD();
    final List<Map<String, dynamic>> result = await database.query(
      'historial_notificaciones',
      where: 'planta_id = ?',
      whereArgs: [plantaId],
      orderBy: 'fecha_envio DESC',
    );
    return List.generate(
      result.length,
      (index) => HistorialNotificacion.fromMap(result[index]),
    );
  }

  static Future<List<HistorialNotificacion>>
  obtenerTodoHistorialNotificaciones() async {
    Database database = await _abrirBD();
    final List<Map<String, dynamic>> result = await database.query(
      'historial_notificaciones',
      orderBy: 'fecha_envio DESC',
      limit: 100, // Limitar a las últimas 100 notificaciones
    );
    return List.generate(
      result.length,
      (index) => HistorialNotificacion.fromMap(result[index]),
    );
  }

  static Future<void> marcarNotificacionCompletada(int historialId) async {
    Database database = await _abrirBD();
    await database.update(
      'historial_notificaciones',
      {
        'completada': 1,
        'fecha_completada': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [historialId],
    );
  }

  static Future<int> limpiarHistorialAntiguo() async {
    Database database = await _abrirBD();
    final fechaLimite = DateTime.now()
        .subtract(const Duration(days: 30))
        .millisecondsSinceEpoch;
    final resultado = await database.delete(
      'historial_notificaciones',
      where: 'fecha_envio < ?',
      whereArgs: [fechaLimite],
    );
    return resultado;
  }

  static Future<int> limpiarTodoHistorial() async {
    Database database = await _abrirBD();
    final resultado = await database.delete(
      'historial_notificaciones',
    );
    return resultado;
  }

  // MÉTODO AUXILIAR PARA OBTENER PLANTA POR ID
  static Future<Planta?> obtenerPlantaPorId(int id, int usuarioId) async {
    Database database = await _abrirBD();
    final List<Map<String, dynamic>> result = await database.query(
      'plantas',
      where: 'id = ? AND usuario_id = ?',
      whereArgs: [id, usuarioId],
    );
    if (result.isNotEmpty) {
      return Planta.fromMap(result.first);
    }
    return null;
  }
}
