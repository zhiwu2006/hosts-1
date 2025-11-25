import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/recording_session.dart';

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
    String path = join(await getDatabasesPath(), 'recordings.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          '''
          CREATE TABLE recordings(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            file_path TEXT,
            file_name TEXT,
            duration INTEGER,
            created_at INTEGER,
            mode INTEGER,
            transcription TEXT
          )
          ''',
        );
      },
    );
  }

  Future<int> insertRecording(RecordingSession session) async {
    final db = await database;
    return await db.insert('recordings', session.toMap());
  }

  Future<List<RecordingSession>> getRecordings() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('recordings', orderBy: 'created_at DESC');
    return List.generate(maps.length, (i) => RecordingSession.fromMap(maps[i]));
  }

  Future<int> deleteRecording(int id) async {
    final db = await database;
    return await db.delete('recordings', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateTranscription(int id, String text) async {
    final db = await database;
    return await db.update(
      'recordings',
      {'transcription': text},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
