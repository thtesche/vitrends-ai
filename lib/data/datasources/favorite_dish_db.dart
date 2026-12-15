import 'dart:convert';
import 'dart:io';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/models/nutrition_result.dart';

class FavoriteDish {
  final int? id;
  final String name;
  final double kcal;
  final double protein;
  final double fat;
  final double carbs;
  final Map<String, double?> microNutrients; // Store as JSON
  final int usageCount;
  final String? imagePath;
  final DateTime createdAt;

  FavoriteDish({
    this.id,
    required this.name,
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carbs,
    required this.microNutrients,
    this.usageCount = 0,
    this.imagePath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'kcal': kcal,
      'protein': protein,
      'fat': fat,
      'carbs': carbs,
      'micro_nutrients': jsonEncode(microNutrients),
      'usage_count': usageCount,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FavoriteDish.fromMap(Map<String, dynamic> map) {
    return FavoriteDish(
      id: map['id'] as int?,
      name: map['name'] as String,
      kcal: map['kcal'] as double,
      protein: map['protein'] as double,
      fat: map['fat'] as double,
      carbs: map['carbs'] as double,
      microNutrients: Map<String, double?>.from(
        jsonDecode(map['micro_nutrients'] as String),
      ),
      usageCount: map['usage_count'] as int,
      imagePath: map['image_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  NutritionResult toNutritionResult() {
    return NutritionResult(
      name: name,
      kcal: kcal,
      protein: protein,
      fat: fat,
      carbs: carbs,
      calcium: microNutrients['calcium'],
      cholesterol: microNutrients['cholesterol'],
      dietaryFiber: microNutrients['dietaryFiber'],
      iron: microNutrients['iron'],
      potassium: microNutrients['potassium'],
      saturatedFat: microNutrients['saturatedFat'],
      sugar: microNutrients['sugar'],
      vitaminA: microNutrients['vitaminA'],
      vitaminC: microNutrients['vitaminC'],
      vitaminD: microNutrients['vitaminD'],
      vitaminE: microNutrients['vitaminE'],
      vitaminB12: microNutrients['vitaminB12'],
      vitaminB6: microNutrients['vitaminB6'],
      vitaminK: microNutrients['vitaminK'],
      zinc: microNutrients['zinc'],
      caffeine: microNutrients['caffeine'],
      water: microNutrients['water'],
      vitaminB1: microNutrients['vitaminB1'],
      vitaminB2: microNutrients['vitaminB2'],
      vitaminB3: microNutrients['vitaminB3'],
      vitaminB5: microNutrients['vitaminB5'],
      biotin: microNutrients['biotin'],
      folate: microNutrients['folate'],
      magnesium: microNutrients['magnesium'],
      manganese: microNutrients['manganese'],
      phosphorus: microNutrients['phosphorus'],
      iodine: microNutrients['iodine'],
      selenium: microNutrients['selenium'],
      copper: microNutrients['copper'],
      chloride: microNutrients['chloride'],
      chromium: microNutrients['chromium'],
      molybdenum: microNutrients['molybdenum'],
      monounsaturatedFat: microNutrients['monounsaturatedFat'],
      polyunsaturatedFat: microNutrients['polyunsaturatedFat'],
      transFat: microNutrients['transFat'],
      unsaturatedFat: microNutrients['unsaturatedFat'],
      sodium: microNutrients['sodium'],
      isMainMeal: true,
    );
  }
}

class PendingFoodScan {
  final int? id;
  final String imagePath;
  final DateTime createdAt;

  PendingFoodScan({this.id, required this.imagePath, required this.createdAt});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory PendingFoodScan.fromMap(Map<String, dynamic> map) {
    return PendingFoodScan(
      id: map['id'] as int?,
      imagePath: map['image_path'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class FavoriteDishDb {
  static Database? _database;
  static String? dbPathOverride;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  static Future<void> reset() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  Future<Database> _initDb() async {
    final dbPath = dbPathOverride ?? await getDatabasesPath();
    final oldPath = join(dbPath, 'standard_dishes.db');
    final newPath = join(dbPath, 'favorite_dishes.db');

    // 1. Migrate database file
    final oldDbFile = File(oldPath);
    if (await oldDbFile.exists() && !await File(newPath).exists()) {
      await oldDbFile.rename(newPath);
    }

    // 2. Migrate image directory
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final oldImgDir = Directory(join(appDir.path, 'standard_dishes'));
      final newImgDir = Directory(join(appDir.path, 'favorite_dishes'));
      if (await oldImgDir.exists() && !await newImgDir.exists()) {
        await oldImgDir.rename(newImgDir.path);
      }
    } catch (_) {
      // Ignore directory migration errors
    }

    return await openDatabase(
      newPath,
      version: 3, // Increment to 3 for pending_food_scans
      onCreate: (db, version) async {
        await _createTable(db);
        await _createPendingScansTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Check if table exists (in case rename happened but table is still old)
          final tables = await db.rawQuery(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='standard_dishes'",
          );
          if (tables.isNotEmpty) {
            await db.execute(
              'ALTER TABLE standard_dishes RENAME TO favorite_dishes',
            );
          } else {
            final favTables = await db.rawQuery(
              "SELECT name FROM sqlite_master WHERE type='table' AND name='favorite_dishes'",
            );
            if (favTables.isEmpty) {
              await _createTable(db);
            }
          }
        }
        if (oldVersion < 3) {
          await _createPendingScansTable(db);
        }
      },
    );
  }

  Future<void> _createPendingScansTable(Database db) async {
    await db.execute('''
      CREATE TABLE pending_food_scans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        image_path TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createTable(Database db) async {
    await db.execute('''
      CREATE TABLE favorite_dishes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        kcal REAL NOT NULL,
        protein REAL NOT NULL,
        fat REAL NOT NULL,
        carbs REAL NOT NULL,
        micro_nutrients TEXT NOT NULL,
        usage_count INTEGER NOT NULL,
        image_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertDish(FavoriteDish dish) async {
    final db = await database;
    return await db.insert('favorite_dishes', dish.toMap());
  }

  Future<List<FavoriteDish>> getAllDishes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'favorite_dishes',
      orderBy: 'usage_count DESC, created_at DESC',
    );
    return List.generate(maps.length, (i) => FavoriteDish.fromMap(maps[i]));
  }

  Future<void> incrementUsage(int id) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE favorite_dishes SET usage_count = usage_count + 1 WHERE id = ?',
      [id],
    );
  }

  Future<void> updateDish(FavoriteDish dish) async {
    final db = await database;
    if (dish.id != null) {
      await db.update(
        'favorite_dishes',
        dish.toMap(),
        where: 'id = ?',
        whereArgs: [dish.id],
      );
    }
  }

  Future<void> deleteDish(int id) async {
    final db = await database;
    await db.delete('favorite_dishes', where: 'id = ?', whereArgs: [id]);
  }

  // Pending Scans
  Future<int> insertPendingScan(PendingFoodScan scan) async {
    final db = await database;
    return await db.insert('pending_food_scans', scan.toMap());
  }

  Future<List<PendingFoodScan>> getPendingScans() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pending_food_scans',
      orderBy: 'created_at ASC', // Process oldest first
    );
    return List.generate(maps.length, (i) => PendingFoodScan.fromMap(maps[i]));
  }

  Future<void> deletePendingScan(int id) async {
    final db = await database;
    await db.delete('pending_food_scans', where: 'id = ?', whereArgs: [id]);
  }
}
