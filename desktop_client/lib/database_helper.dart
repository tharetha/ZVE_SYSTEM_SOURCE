import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    // Initialize FFI for desktop support
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    String path = join(await getDatabasesPath(), 'zve_offline_node.db');
    return await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (Database db, int version) async {
          // Table for offline citations
          await db.execute('''
            CREATE TABLE citations (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nrc_number TEXT,
              offense_id TEXT,
              amount REAL,
              timestamp TEXT,
              officer_id TEXT,
              signature TEXT,
              synced INTEGER DEFAULT 0
            )
          ''');

          // Table for offline voter verification (ECZ)
          await db.execute('''
            CREATE TABLE voter_logs (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              voter_id TEXT,
              timestamp TEXT,
              polling_station_id TEXT,
              voter_signature TEXT,
              synced INTEGER DEFAULT 0
            )
          ''');

          // Table for cached public keys / CRLs
          await db.execute('''
            CREATE TABLE revocation_list (
              nrc_number TEXT PRIMARY KEY,
              reason TEXT,
              revoked_at TEXT
            )
          ''');
        },
      ),
    );
  }

  Future<void> insertCitation(Map<String, dynamic> citation) async {
    final db = await database;
    await db.insert('citations', citation);
  }

  Future<void> insertVoterLog(Map<String, dynamic> log) async {
    final db = await database;
    await db.insert('voter_logs', log);
  }

  Future<List<Map<String, dynamic>>> getUnsyncedCitations() async {
    final db = await database;
    return await db.query('citations', where: 'synced = 0');
  }

  Future<List<Map<String, dynamic>>> getUnsyncedVoterLogs() async {
    final db = await database;
    return await db.query('voter_logs', where: 'synced = 0');
  }

  Future<void> markAsSynced(String table, int id) async {
    final db = await database;
    await db.update(table, {'synced': 1}, where: 'id = ?', whereArgs: [id]);
  }
}
