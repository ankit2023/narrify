import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../core/models/history_item.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'tts_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE history(
        id TEXT PRIMARY KEY,
        text TEXT,
        voiceId TEXT,
        voiceName TEXT,
        fileName TEXT,
        createdAt TEXT
      )
    ''');
  }

  // History Operations
  Future<List<HistoryItem>> getHistory() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('history', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) => HistoryItem.fromJson(maps[i]));
  }

  Future<void> insertHistoryItem(HistoryItem item) async {
    final db = await database;
    await db.insert(
      'history',
      item.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteHistoryItem(String id) async {
    final db = await database;
    await db.delete(
      'history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('history');
  }
}
