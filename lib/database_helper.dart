import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      join(dbPath, 'tani_cerdas.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE plants (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL, variety TEXT, planting_date TEXT NOT NULL,
          harvest_date TEXT, area REAL DEFAULT 0, notes TEXT)''');
        await db.execute('''CREATE TABLE schedules (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          plant_id INTEGER, title TEXT NOT NULL, kind TEXT NOT NULL,
          due_at TEXT NOT NULL, notes TEXT, notification_id INTEGER,
          done INTEGER DEFAULT 0,
          FOREIGN KEY(plant_id) REFERENCES plants(id) ON DELETE SET NULL)''');
        await db.execute('''CREATE TABLE harvests (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          plant_id INTEGER, harvest_date TEXT NOT NULL, quantity REAL NOT NULL,
          unit TEXT NOT NULL, notes TEXT,
          FOREIGN KEY(plant_id) REFERENCES plants(id) ON DELETE SET NULL)''');
        await db.execute('''CREATE TABLE commodities (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE, price REAL NOT NULL,
          unit TEXT NOT NULL, market TEXT, updated_at TEXT NOT NULL)''');
        final now = DateTime.now().toIso8601String();
        for (final item in [
          ['Beras', 14500.0, 'kg', 'Contoh harga'],
          ['Jagung', 6200.0, 'kg', 'Contoh harga'],
          ['Cabai Merah', 38000.0, 'kg', 'Contoh harga'],
          ['Tomat', 9000.0, 'kg', 'Contoh harga'],
          ['Bawang Merah', 32000.0, 'kg', 'Contoh harga'],
        ]) {
          await db.insert('commodities', {'name': item[0], 'price': item[1], 'unit': item[2], 'market': item[3], 'updated_at': now});
        }
      },
    );
    return _db!;
  }

  Future<List<Map<String, Object?>>> all(String table, {String? orderBy}) async =>
      (await database).query(table, orderBy: orderBy);
  Future<int> insert(String table, Map<String, Object?> values) async => (await database).insert(table, values);
  Future<int> update(String table, Map<String, Object?> values, int id) async =>
      (await database).update(table, values, where: 'id = ?', whereArgs: [id]);
  Future<int> delete(String table, int id) async => (await database).delete(table, where: 'id = ?', whereArgs: [id]);
  Future<List<Map<String, Object?>>> plants() async => (await database).query('plants', orderBy: 'planting_date DESC');
  Future<List<Map<String, Object?>>> schedules() async => (await database).rawQuery('''SELECT schedules.*, plants.name AS plant_name FROM schedules LEFT JOIN plants ON plants.id = schedules.plant_id ORDER BY due_at ASC''');
  Future<List<Map<String, Object?>>> harvests() async => (await database).rawQuery('''SELECT harvests.*, plants.name AS plant_name FROM harvests LEFT JOIN plants ON plants.id = harvests.plant_id ORDER BY harvest_date DESC''');
}
