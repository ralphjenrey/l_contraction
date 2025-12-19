import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/contraction.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('contractions.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE contractions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        startTime INTEGER NOT NULL,
        endTime INTEGER,
        intervalSeconds INTEGER,
        intensity TEXT
      )
    ''');
  }

  Future<int> insertContraction(Contraction contraction) async {
    final db = await database;
    return await db.insert(
      'contractions',
      {
        'startTime': contraction.startTime.millisecondsSinceEpoch,
        'endTime': contraction.endTime?.millisecondsSinceEpoch,
        'intervalSeconds': contraction.interval?.inSeconds,
        'intensity': contraction.intensity,
      },
    );
  }

  Future<int> updateContraction(int id, Contraction contraction) async {
    final db = await database;
    return await db.update(
      'contractions',
      {
        'startTime': contraction.startTime.millisecondsSinceEpoch,
        'endTime': contraction.endTime?.millisecondsSinceEpoch,
        'intervalSeconds': contraction.interval?.inSeconds,
        'intensity': contraction.intensity,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Contraction>> getAllContractions() async {
    final db = await database;
    final result = await db.query(
      'contractions',
      orderBy: 'startTime DESC',
    );

    return result.map((json) => Contraction(
      startTime: DateTime.fromMillisecondsSinceEpoch(json['startTime'] as int),
      endTime: json['endTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['endTime'] as int)
          : null,
      interval: json['intervalSeconds'] != null
          ? Duration(seconds: json['intervalSeconds'] as int)
          : null,
      intensity: json['intensity'] as String?,
    )).toList();
  }

  Future<int> deleteAllContractions() async {
    final db = await database;
    return await db.delete('contractions');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
