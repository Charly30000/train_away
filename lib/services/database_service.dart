import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:train_away/models/reserva.dart';

class DatabaseService {
  DatabaseService({this._fabrica, this._ruta});

  static final DatabaseService instance = DatabaseService();

  static const _nombreFichero = 'train_away.db';
  static const _version = 2;
  static const _tablaReservas = 'reservas';
  static const _tablaMigracion = 'reservas_v2';

  final DatabaseFactory? _fabrica;
  final String? _ruta;
  Future<Database>? _baseDeDatos;

  Future<Database> get _db => _baseDeDatos ??= _abrir();

  Future<Database> _abrir() async {
    final fabrica = _fabrica ?? databaseFactory;
    final ruta =
        _ruta ?? join(await fabrica.getDatabasesPath(), _nombreFichero);
    return fabrica.openDatabase(
      ruta,
      options: OpenDatabaseOptions(
        version: _version,
        onCreate: _crearTablas,
        onUpgrade: _migrar,
      ),
    );
  }

  Future<void> _crearTablas(Database db, int version) =>
      _crearTablaReservas(db, _tablaReservas);

  Future<void> _crearTablaReservas(Database db, String tabla) async {
    await db.execute('''
      CREATE TABLE $tabla (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        origen TEXT NOT NULL,
        destino TEXT NOT NULL,
        numero_pasajeros INTEGER NOT NULL,
        categoria TEXT NOT NULL,
        opciones_viaje TEXT NOT NULL,
        fecha_hora_viaje TEXT NOT NULL
      )
    ''');
  }

  Future<void> _migrar(Database db, int anterior, int nueva) async {
    if (anterior < 2) {
      // onUpgrade ya se ejecuta en una transacción: un fallo conserva la v1.
      final filas = await db.query(_tablaReservas);
      await _crearTablaReservas(db, _tablaMigracion);
      for (final fila in filas) {
        final fecha = DateTime.fromMillisecondsSinceEpoch(
          fila['fecha_hora_viaje'] as int,
        );
        await db.insert(_tablaMigracion, {
          ...fila,
          'fecha_hora_viaje': fecha.toIso8601String(),
        });
      }
      await db.execute('DROP TABLE $_tablaReservas');
      await db.execute(
        'ALTER TABLE $_tablaMigracion RENAME TO $_tablaReservas',
      );
    }
  }

  Future<int> insertarReserva(Reserva reserva) async {
    if (reserva.origen.trim().toLowerCase() ==
        reserva.destino.trim().toLowerCase()) {
      throw ArgumentError('El origen y el destino deben ser distintos.');
    }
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
