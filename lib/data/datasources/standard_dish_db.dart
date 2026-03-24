import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../domain/models/nutrition_result.dart';

class StandardDish {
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

  StandardDish({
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

  factory StandardDish.fromMap(Map<String, dynamic> map) {
    return StandardDish(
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
      isMainMeal: true, // Standard dishes are usually main meals
    );
  }
}

class StandardDishDb {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'standard_dishes.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE standard_dishes (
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
      },
    );
  }

  Future<int> insertDish(StandardDish dish) async {
    final db = await database;
    return await db.insert('standard_dishes', dish.toMap());
  }

  Future<List<StandardDish>> getAllDishes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'standard_dishes',
      orderBy: 'usage_count DESC, created_at DESC',
    );
    return List.generate(maps.length, (i) => StandardDish.fromMap(maps[i]));
  }

  Future<void> incrementUsage(int id) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE standard_dishes SET usage_count = usage_count + 1 WHERE id = ?',
      [id],
    );
  }

  Future<void> deleteDish(int id) async {
    final db = await database;
    await db.delete('standard_dishes', where: 'id = ?', whereArgs: [id]);
  }
}
