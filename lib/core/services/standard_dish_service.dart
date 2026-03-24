import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../data/datasources/standard_dish_db.dart';
import '../../domain/models/nutrition_result.dart';

class StandardDishService {
  final StandardDishDb _db = StandardDishDb();

  Future<void> saveAsStandardDish({
    required NutritionResult result,
    required String originalImagePath,
  }) async {
    // 1. Copy image to permanent local storage
    final appDir = await getApplicationDocumentsDirectory();
    final dishesDir = Directory(p.join(appDir.path, 'standard_dishes'));
    if (!await dishesDir.exists()) {
      await dishesDir.create(recursive: true);
    }

    final fileName = 'dish_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final newPath = p.join(dishesDir.path, fileName);

    // Copy the file
    await File(originalImagePath).copy(newPath);

    // 2. Prepare StandardDish object
    final dish = StandardDish(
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
      },
      imagePath: newPath,
      createdAt: DateTime.now(),
    );

    // 3. Insert into DB
    await _db.insertDish(dish);
  }

  Future<List<StandardDish>> getStandardDishes() async {
    return await _db.getAllDishes();
  }

  Future<void> logUsage(int id) async {
    await _db.incrementUsage(id);
  }

  Future<void> addDish(StandardDish dish) async {
    await _db.insertDish(dish);
  }

  Future<void> deleteDish(StandardDish dish, {bool deleteFile = true}) async {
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
