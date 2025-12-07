import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';

class DBHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  initDb() async {
    String path = join(await getDatabasesPath(), "matrimony.db");
    // Log database path for easy inspection in console
    // You can copy this path and pull the DB via Device File Explorer
    // or confirm it's the same shown in the Database Inspector
    // Note: It will appear as (closed) until your app performs a DB operation
    // in the current running process.
    // ignore: avoid_print
    print("[DBHelper] Opening SQLite DB at: $path");
    return await openDatabase(path, version: 3, onCreate: _onCreate, onUpgrade: _onUpgrade);
  }

  _onCreate(Database db, int version) async {
    await db.execute("""
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firstname TEXT,
        lastname TEXT,
        mobile TEXT UNIQUE,
        gender TEXT,
        dob TEXT,
        height TEXT,
        weight TEXT,
        nationality TEXT,
        maritalStatus TEXT,
        profession TEXT,
        password TEXT,
        photoPath TEXT
      )
    """);

    await db.execute("""
      CREATE TABLE likes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER,
        name TEXT,
        age TEXT,
        city TEXT,
        image TEXT,
        UNIQUE(userId, name)
      )
    """);
  }

  _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute("""
        CREATE TABLE IF NOT EXISTS likes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          userId INTEGER,
          name TEXT,
          age TEXT,
          city TEXT,
          image TEXT,
          UNIQUE(userId, name)
        )
      """);
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE users ADD COLUMN photoPath TEXT');
    }
  }

  Future<int> insertUser(Map<String, dynamic> user) async {
    var dbClient = await db;
    return await dbClient.insert("users", user,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, dynamic>?> getUser(
      String mobile, String password) async {
    var dbClient = await db;
    List<Map<String, dynamic>> res = await dbClient.query(
      "users",
      where: "mobile = ? AND password = ?",
      whereArgs: [mobile, password],
    );
    if (res.isNotEmpty) {
      return res.first;
    }
    return null;
  }

  Future<int> updateUser(Map<String, dynamic> user) async {
    var dbClient = await db;
    final updated = Map<String, dynamic>.from(user);
    final dynamic idValue = updated.remove('id');
    final String? mobileValue = updated['mobile'] as String?;

    int rows = 0;
    if (idValue is int) {
      rows = await dbClient.update(
        'users',
        updated,
        where: 'id = ?',
        whereArgs: [idValue],
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    // Fallback: if id-based update did not affect a row, try mobile (if present)
    if (rows == 0 && mobileValue != null && mobileValue.isNotEmpty) {
      rows = await dbClient.update(
        'users',
        updated,
        where: 'mobile = ?',
        whereArgs: [mobileValue],
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      // ignore: avoid_print
      print('[DBHelper] updateUser fallback by mobile=$mobileValue affectedRows=$rows');
    } else {
      // ignore: avoid_print
      print('[DBHelper] updateUser by id=$idValue affectedRows=$rows');
    }

    return rows;
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    var dbClient = await db;
    final res = await dbClient.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    if (res.isNotEmpty) return res.first;
    return null;
  }

  // Likes APIs
  Future<List<Map<String, String>>> getLikes(int userId) async {
    final dbc = await db;
    final res = await dbc.query('likes', where: 'userId = ?', whereArgs: [userId]);
    return res
        .map((e) => {
              'name': (e['name'] ?? '') as String,
              'age': (e['age'] ?? '') as String,
              'city': (e['city'] ?? '') as String,
              'image': (e['image'] ?? '') as String,
            })
        .toList();
  }

  Future<void> addLike({required int userId, required Map<String, String> profile}) async {
    final dbc = await db;
    await dbc.insert(
      'likes',
      {
        'userId': userId,
        'name': profile['name'],
        'age': profile['age'],
        'city': profile['city'],
        'image': profile['image'],
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<int> removeLike({required int userId, required String name}) async {
    final dbc = await db;
    return await dbc.delete('likes', where: 'userId = ? AND name = ?', whereArgs: [userId, name]);
  }
}
