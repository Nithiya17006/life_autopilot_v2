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
      version: 3,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  //==================================================
  // CREATE DATABASE
  //==================================================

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
        deadline TEXT,
        priority TEXT,
        status TEXT,
        category TEXT,
        isFlexible INTEGER,
        isRepeated INTEGER,
        reminderMinutes INTEGER,
        missedCount INTEGER,
        createdAt TEXT,
        startedAt TEXT,
        completedAt TEXT,
        location TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE task_history(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        taskId INTEGER,
        action TEXT,
        reason TEXT,
        timestamp TEXT
      )
    ''');
  }

  //==================================================
  // DATABASE UPGRADE
  //==================================================

  static Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {

    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE tasks ADD COLUMN deadline TEXT",
      );
    }

    if (oldVersion < 3) {
      await db.execute(
        "ALTER TABLE tasks ADD COLUMN startedAt TEXT",
      );

      await db.execute('''
        CREATE TABLE IF NOT EXISTS task_history(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          taskId INTEGER,
          action TEXT,
          reason TEXT,
          timestamp TEXT
        )
      ''');
    }
  }

  //==================================================
  // INSERT TASK
  //==================================================

  static Future<int> insertTask(Task task) async {
    final db = await database;

    return await db.insert(
      "tasks",
      task.toMap(),
    );
  }

  //==================================================
  // GET ALL TASKS
  //==================================================

  static Future<List<Task>> getTasks() async {
    final db = await database;

    final maps = await db.query(
      "tasks",
      orderBy: "startDateTime ASC",
    );

    return maps.map(Task.fromMap).toList();
  }

  //==================================================
  // GET SINGLE TASK
  //==================================================

  static Future<Task?> getTask(int id) async {
    final db = await database;

    final maps = await db.query(
      "tasks",
      where: "id = ?",
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;

    return Task.fromMap(maps.first);
  }

  //==================================================
  // UPDATE TASK
  //==================================================

  static Future<void> updateTask(Task task) async {
    final db = await database;

    await db.update(
      "tasks",
      task.toMap(),
      where: "id = ?",
      whereArgs: [task.id],
    );
  }

  //==================================================
  // BULK UPDATE
  //==================================================

  static Future<void> updateTasks(
    List<Task> tasks,
  ) async {
    final db = await database;

    final batch = db.batch();

    for (final task in tasks) {
      batch.update(
        "tasks",
        task.toMap(),
        where: "id = ?",
        whereArgs: [task.id],
      );
    }

    await batch.commit(
      noResult: true,
    );
  }

  //==================================================
  // DELETE
  //==================================================

  static Future<void> deleteTask(int id) async {
    final db = await database;

    await db.delete(
      "tasks",
      where: "id = ?",
      whereArgs: [id],
    );
  }

  //==================================================
  // TRANSACTION
  //==================================================

  static Future<void> runTransaction(
    Future<void> Function(Transaction txn) action,
  ) async {
    final db = await database;

    await db.transaction(action);
  }

  //==================================================
  // TASK HISTORY
  //==================================================

  static Future<void> addHistory({
    required int taskId,
    required String action,
    required String reason,
  }) async {

    final db = await database;

    await db.insert(
      "task_history",
      {
        "taskId": taskId,
        "action": action,
        "reason": reason,
        "timestamp": DateTime.now().toIso8601String(),
      },
    );
  }

  //==================================================
  // CLEAR (Testing)
  //==================================================

  static Future<void> clearTasks() async {
    final db = await database;

    await db.delete("tasks");
  }
}