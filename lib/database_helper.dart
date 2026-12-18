import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'goals.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE goals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            subject TEXT NOT NULL,
            hours INTEGER NOT NULL,
            done INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertGoal(Map<String, dynamic> goal) async {
    final db = await database;
    return db.insert('goals', {
      'subject': goal['subject'],
      'hours': goal['hours'],
      'done': (goal['done'] == true) ? 1 : 0,
    });
  }

  Future<List>> getGoals() async {
    final db = await database;
    final rows = await db.query('goals', orderBy: 'id ASC');

    // SQLite has no bool, so convert 1/0 back for the UI
    return rows
        .map(
          (row) => {
            'id': row['id'],
            'subject': row['subject'],
            'hours': row['hours'],
            'done': (row['done'] as int) == 1,
          },
        )
        .toList();
  }

  Future<int> updateGoal(int id, bool done) async {
    final db = await database;
    return db.update(
      'goals',
      {'done': done ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteGoal(int id) async {
    final db = await database;
    return db.delete(
      'goals',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}