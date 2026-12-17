import 'package:sqflite/sqflite.dart';

import '../contract/services.dart';
import '../models/appointment.dart';
import '../variant.dart';

class SqfliteAppointmentStore implements AppointmentStore {
    
  SqfliteAppointmentStore({DatabaseFactory? factory, String? path})
    : _factory = factory ?? databaseFactory,
      _path = path;

  final DatabaseFactory _factory;
  final String? _path;
  Database? _db;

  Future<Database> openDb() async => _db ??= await _factory.openDatabase(
    _path ?? '${await _factory.getDatabasesPath()}/medibook.db',
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE appointments (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          doctorId INTEGER NOT NULL,
          doctorName TEXT NOT NULL,
          patientName TEXT NOT NULL,
          phone TEXT NOT NULL,
          date TEXT NOT NULL,
          time TEXT NOT NULL,
          userEmail TEXT NOT NULL
        )'''),
    ),
  );

  @override
  Future<int> insert(Appointment appointment) async {
    final db = await openDb();
    return db.insert('appointments', appointment.toMap()..remove('id'));
  }

  @override
  Future<List<Appointment>> getAll() async {
    final db = await openDb();
    final order = sortNewestFirst ? 'DESC' : 'ASC';
    final rows = await db.query(
      'appointments',
      orderBy: 'date $order, time $order',
    );
    return rows.map(Appointment.fromMap).toList();
  }

  @override
  Future<void> delete(int id) async {
    final db = await openDb();
    await db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
