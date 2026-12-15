
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  // Singleton pattern
  static final DBHelper instance = DBHelper._init();

  static Database? _database;

  DBHelper._init();

  // Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('buswatch.db');
    return _database!;
  }

  // Initialize database
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  // Create tables
  Future<void> _createDB(Database db, int version) async {

    // Table 1: Bus Lines
    await db.execute('''
      CREATE TABLE bus_lines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        start_point TEXT NOT NULL,
        end_point TEXT NOT NULL
      )
    ''');

    // Table 2: Bus Stops
    await db.execute('''
      CREATE TABLE bus_stops (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        stop_order INTEGER NOT NULL,
        mins_from_prev INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (line_id)
          REFERENCES bus_lines(id)
          ON DELETE CASCADE,
        UNIQUE(line_id, stop_order)
      )
    ''');

    // Table 3: Reports
    await db.execute('''
      CREATE TABLE reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id INTEGER NOT NULL,
        stop_id INTEGER NOT NULL,
        status TEXT NOT NULL,
        crowd_level INTEGER NOT NULL
          CHECK(crowd_level BETWEEN 1 AND 3),
        reported_at TEXT NOT NULL,
        FOREIGN KEY (line_id)
          REFERENCES bus_lines(id)
          ON DELETE CASCADE,
        FOREIGN KEY (stop_id)
          REFERENCES bus_stops(id)
          ON DELETE CASCADE
      )
    ''');

    // Indexes for faster queries
    await db.execute('''
      CREATE INDEX idx_stops_line
      ON bus_stops(line_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_reports_line_date
      ON reports(line_id, reported_at)
    ''');
  }

  // Insert a bus line
  Future<int> insertLine(Map<String, dynamic> data) async {
    final db = await database;

    return await db.insert(
      'bus_lines',
      data,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Get all bus lines
  Future<List<Map<String, dynamic>>> getAllLines() async {
    final db = await database;

    return await db.query(
      'bus_lines',
      orderBy: 'id ASC',
    );
  }

  // Get stops of a line
  Future<List<Map<String, dynamic>>> getStopsByLine(int lineId) async {
    final db = await database;

    return await db.query(
      'bus_stops',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'stop_order ASC',
    );
  }

  // Insert a report
  Future<int> insertReport(Map<String, dynamic> data) async {
    final db = await database;

    return await db.insert('reports', data);
  }

  // Get latest reports
  Future<List<Map<String, dynamic>>> getLatestReports() async {
    final db = await database;

    return await db.query(
      'reports',
      orderBy: 'reported_at DESC',
      limit: 20,
    );
  }

  // Get the latest report of a specific bus line
  Future<Map<String, dynamic>?> getLatestReportByLine(
      int lineId,
      ) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT
        reports.*,
        bus_stops.name AS reported_stop_name,
        bus_stops.stop_order AS reported_stop_order
      FROM reports
      INNER JOIN bus_stops
        ON reports.stop_id = bus_stops.id
      WHERE reports.line_id = ?
        AND bus_stops.line_id = reports.line_id
      ORDER BY reports.reported_at DESC
      LIMIT 1
      ''',
      [lineId],
    );

    if (result.isEmpty) return null;

    return result.first;
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}

