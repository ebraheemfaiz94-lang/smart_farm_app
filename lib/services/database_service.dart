import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'farm.db');

    return await openDatabase(
      path,
      version: 4, // 🔥 زدنا النسخة
      onCreate: (db, version) async {

        // 📊 جدول القرارات
        await db.execute('''
        CREATE TABLE decisions(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          crop TEXT,
          stage TEXT,
          moisture REAL,
          temp REAL,
          decision TEXT
        )
        ''');

        // 🌱 تعلم الماء
        await db.execute('''
        CREATE TABLE crop_learning(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          crop TEXT,
          stage TEXT,
          soil TEXT,
          weather TEXT,
          avg_water REAL,
          times INTEGER
        )
        ''');

        // 🔥 NEW: تعلم السماد
        await db.execute('''
        CREATE TABLE fertilizer_learning(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          crop TEXT,
          stage TEXT,
          avg_n REAL,
          avg_p REAL,
          avg_k REAL,
          times INTEGER
        )
        ''');
      },
    );
  }

  // =========================
  // 📊 DECISIONS
  // =========================

  static Future<void> insertDecision(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('decisions', data);
  }

  static Future<List<Map<String, dynamic>>> getDecisions(
      String crop, String stage) async {
    final db = await database;

    return await db.query(
      'decisions',
      where: 'crop = ? AND stage = ?',
      whereArgs: [crop, stage],
    );
  }

  // =========================
  // 💧 WATER LEARNING
  // =========================

  static Future<void> updateLearning({
    required String crop,
    required String stage,
    required String soil,
    required String weather,
    required double waterUsed,
  }) async {
    final db = await database;

    var result = await db.query(
      'crop_learning',
      where: 'crop = ? AND stage = ? AND soil = ? AND weather = ?',
      whereArgs: [crop, stage, soil, weather],
    );

    if (result.isEmpty) {
      await db.insert('crop_learning', {
        "crop": crop,
        "stage": stage,
        "soil": soil,
        "weather": weather,
        "avg_water": waterUsed,
        "times": 1,
      });
    } else {
      double oldAvg = (result.first['avg_water'] as num).toDouble();
      int times = (result.first['times'] as num).toInt();

      double newAvg = ((oldAvg * times) + waterUsed) / (times + 1);

      await db.update(
        'crop_learning',
        {
          "avg_water": newAvg,
          "times": times + 1,
        },
        where: 'crop = ? AND stage = ? AND soil = ? AND weather = ?',
        whereArgs: [crop, stage, soil, weather],
      );
    }
  }

  static Future<double?> getLearnedWater(
    String crop,
    String stage,
    String soil,
    String weather,
  ) async {

    final db = await database;

    var result = await db.query(
      'crop_learning',
      where: 'crop = ? AND stage = ? AND soil = ? AND weather = ?',
      whereArgs: [crop, stage, soil, weather],
    );

    if (result.isEmpty) return null;

    return (result.first['avg_water'] as num).toDouble();
  }

  // =========================
  // 🌿 FERTILIZER LEARNING
  // =========================

  static Future<void> updateFertilizer({
    required String crop,
    required String stage,
    required double n,
    required double p,
    required double k,
  }) async {

    final db = await database;

    var result = await db.query(
      'fertilizer_learning',
      where: 'crop = ? AND stage = ?',
      whereArgs: [crop, stage],
    );
    if (result.isEmpty) {
      await db.insert('fertilizer_learning', {
        "crop": crop,
        "stage": stage,
        "avg_n": n,
        "avg_p": p,
        "avg_k": k,
        "times": 1,
      });
    } else {
      double oldN = (result.first['avg_n'] as num).toDouble();
      double oldP = (result.first['avg_p'] as num).toDouble();
      double oldK = (result.first['avg_k'] as num).toDouble();
      int times = (result.first['times'] as num).toInt();

      double newN = ((oldN * times) + n) / (times + 1);
      double newP = ((oldP * times) + p) / (times + 1);
      double newK = ((oldK * times) + k) / (times + 1);

      await db.update(
        'fertilizer_learning',
        {
          "avg_n": newN,
          "avg_p": newP,
          "avg_k": newK,
          "times": times + 1,
        },
        where: 'crop = ? AND stage = ?',
        whereArgs: [crop, stage],
      );
    }
  }

  static Future<Map<String, double>?> getLearnedFertilizer(
      String crop, String stage) async {

    final db = await database;

    var result = await db.query(
      'fertilizer_learning',
      where: 'crop = ? AND stage = ?',
      whereArgs: [crop, stage],
    );

    if (result.isEmpty) return null;

    return {
      "N": (result.first['avg_n'] as num).toDouble(),
      "P": (result.first['avg_p'] as num).toDouble(),
      "K": (result.first['avg_k'] as num).toDouble(),
    };
  }
}