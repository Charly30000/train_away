import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:train_away/models/reserva.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const _nombreFichero = 'train_away.db';
  static const _version = 1;
  static const _tablaReservas = 'reservas';

  Future<Database>? _baseDeDatos;

  Future<Database> get _db => _baseDeDatos ??= _abrir();

  Future<Database> _abrir() async {
    final ruta = join(await getDatabasesPath(), _nombreFichero);
    return openDatabase(ruta, version: _version, onCreate: _crearTablas);
  }

  Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tablaReservas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        origen TEXT NOT NULL,
        destino TEXT NOT NULL,
        numero_pasajeros INTEGER NOT NULL,
        categoria TEXT NOT NULL,
        opciones_viaje TEXT NOT NULL,
        fecha_hora_viaje INTEGER NOT NULL
      )
    ''');
  }
    Future<int> insertarReserva(Reserva reserva) async {
    final db = await _db;
    return db.insert(_tablaReservas, reserva.toMap());
  }

  Future<List<Reserva>> obtenerReservas() async {
    final db = await _db;
    final filas = await db.query(
      _tablaReservas,
      orderBy: 'fecha_hora_viaje ASC',
    );
    return filas.map(Reserva.fromMap).toList();
  }

  Future<Reserva?> obtenerReserva(int id) async {
    final db = await _db;
    final filas = await db.query(
      _tablaReservas,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return filas.isEmpty ? null : Reserva.fromMap(filas.first);
  }
}