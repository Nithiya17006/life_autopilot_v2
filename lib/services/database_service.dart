import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/task.dart';

class DatabaseService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();

    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(databasePath, "life_autopilot.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  static Future<void> _createDatabase(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE tasks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        description TEXT,
        startDateTime TEXT,
        endDateTime TEXT,
        priority TEXT,
        status TEXT,
        category TEXT,
        isFlexible INTEGER,
        isRepeated INTEGER,
        reminderMinutes INTEGER,
        missedCount INTEGER,
        createdAt TEXT,
        completedAt TEXT,
        location TEXT
      )
    ''');
  }
  // Insert Task
static Future<int> insertTask(Task task) async {
  final db = await database;

  return await db.insert(
    "tasks",
    task.toMap(),
  );
}
// Get All Tasks
static Future<List<Task>> getTasks() async {
  final db = await database;

  final List<Map<String, dynamic>> maps =
      await db.query(
        "tasks",
        orderBy: "startDateTime ASC",
      );

  return maps
      .map((task) => Task.fromMap(task))
      .toList();
}

static Future<void> deleteTask(int id) async {
  final db = await database;

  await db.delete(
    "tasks",
    where: "id = ?",
    whereArgs: [id],
  );
}

static Future<void> updateTask(Task task) async {
  final db = await database;

  await db.update(
    "tasks",
    task.toMap(),
    where: "id = ?",
    whereArgs: [task.id],
  );
}
}