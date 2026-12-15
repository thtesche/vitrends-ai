import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../data/datasources/favorite_dish_db.dart';
import '../../domain/models/nutrition_result.dart';

class FavoriteDishService {
  final FavoriteDishDb _db = FavoriteDishDb();

  Future<void> saveAsFavoriteDish({
    required NutritionResult result,
    required String originalImagePath,
  }) async {
    // 1. Copy image to permanent local storage
    final appDir = await getApplicationDocumentsDirectory();
    final dishesDir = Directory(p.join(appDir.path, 'favorite_dishes'));
    if (!await dishesDir.exists()) {
      await dishesDir.create(recursive: true);
    }

    final fileName = 'dish_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final newPath = p.join(dishesDir.path, fileName);

    // Copy the file
    await File(originalImagePath).copy(newPath);

    // 2. Prepare FavoriteDish object
    final dish = FavoriteDish(
      name: result.name,
      kcal: result.kcal,
      protein: result.protein,
      fat: result.fat,
      carbs: result.carbs,
      microNutrients: {
        'calcium': result.calcium,
        'cholesterol': result.cholesterol,
        'dietaryFiber': result.dietaryFiber,
        'iron': result.iron,
        'potassium': result.potassium,
        'saturatedFat': result.saturatedFat,
        'sugar': result.sugar,
        'vitaminA': result.vitaminA,
        'vitaminC': result.vitaminC,
        'vitaminD': result.vitaminD,
        'vitaminE': result.vitaminE,
        'vitaminB12': result.vitaminB12,
        'vitaminB6': result.vitaminB6,
        'vitaminK': result.vitaminK,
        'zinc': result.zinc,
        'caffeine': result.caffeine,
        'water': result.water,
        'vitaminB1': result.vitaminB1,
        'vitaminB2': result.vitaminB2,
        'vitaminB3': result.vitaminB3,
        'vitaminB5': result.vitaminB5,
        'biotin': result.biotin,
        'folate': result.folate,
        'magnesium': result.magnesium,
        'manganese': result.manganese,
        'phosphorus': result.phosphorus,
        'iodine': result.iodine,
        'selenium': result.selenium,
        'copper': result.copper,
        'chloride': result.chloride,
        'chromium': result.chromium,
        'molybdenum': result.molybdenum,
        'monounsaturatedFat': result.monounsaturatedFat,
        'polyunsaturatedFat': result.polyunsaturatedFat,
        'transFat': result.transFat,
        'unsaturatedFat': result.unsaturatedFat,
        'sodium': result.sodium,
      },
      imagePath: newPath,
      createdAt: DateTime.now(),
    );

    // 3. Insert into DB
    await _db.insertDish(dish);
  }

  Future<List<FavoriteDish>> getFavoriteDishes() async {
    return await _db.getAllDishes();
  }

  Future<void> logUsage(int id) async {
    await _db.incrementUsage(id);
  }

  Future<void> updateDish(FavoriteDish dish) async {
    await _db.updateDish(dish);
  }

  Future<void> addDish(FavoriteDish dish) async {
    await _db.insertDish(dish);
  }

  Future<void> deleteDish(FavoriteDish dish, {bool deleteFile = true}) async {
    if (dish.id != null) {
      await _db.deleteDish(dish.id!);

      if (deleteFile && dish.imagePath != null) {
        await deleteImageFile(dish.imagePath!);
      }
    }
  }

  Future<void> deleteImageFile(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
