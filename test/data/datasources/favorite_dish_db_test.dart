import 'package:flutter_test/flutter_test.dart';
import 'package:vitrends_ai/data/datasources/favorite_dish_db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p;

import 'dart:io';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late String dbDir;

  setUp(() async {
    final tempDir = await Directory.systemTemp.createTemp('db_test');
    dbDir = tempDir.path;
    FavoriteDishDb.dbPathOverride = dbDir;
  });

  tearDown(() async {
    await FavoriteDishDb.reset();
    final dbFile = File(p.join(dbDir, 'favorite_dishes.db'));
    if (await dbFile.exists()) {
      await dbFile.delete();
    }
  });

  test('PendingFoodScan CRUD operations', () async {
    final dbHandler = FavoriteDishDb();

    final scan1 = PendingFoodScan(
      imagePath: 'path/1.jpg',
      createdAt: DateTime(2023, 1, 1, 12, 0),
    );
    final scan2 = PendingFoodScan(
      imagePath: 'path/2.jpg',
      createdAt: DateTime(2023, 1, 1, 10, 0), // Older
    );

    await dbHandler.insertPendingScan(scan1);
    await dbHandler.insertPendingScan(scan2);

    final scans = await dbHandler.getPendingScans();

    expect(scans.length, 2);
    // Should be ordered by createdAt ASC (oldest first)
    expect(scans.first.imagePath, 'path/2.jpg');
    expect(scans.last.imagePath, 'path/1.jpg');

    await dbHandler.deletePendingScan(scans.first.id!);
    final remaining = await dbHandler.getPendingScans();
    expect(remaining.length, 1);
    expect(remaining.first.imagePath, 'path/1.jpg');
  });

  test('FavoriteDish CRUD operations', () async {
    final dbHandler = FavoriteDishDb();

    final dish = FavoriteDish(
      name: 'Test Dish',
      kcal: 500,
      protein: 20,
      fat: 10,
      carbs: 80,
      microNutrients: {'vitaminC': 50.0},
      createdAt: DateTime.now(),
    );

    final id = await dbHandler.insertDish(dish);
    final dishes = await dbHandler.getAllDishes();
    expect(dishes.any((d) => d.id == id), true);

    final toUpdate = FavoriteDish(
      id: id,
      name: 'Updated Dish',
      kcal: 600,
      protein: 25,
      fat: 15,
      carbs: 90,
      microNutrients: {'vitaminC': 60.0},
      createdAt: dish.createdAt,
    );

    await dbHandler.updateDish(toUpdate);
    final updatedDishes = await dbHandler.getAllDishes();
    final updated = updatedDishes.firstWhere((d) => d.id == id);

    expect(updated.name, 'Updated Dish');
    expect(updated.kcal, 600);
    expect(updated.protein, 25);
    expect(updated.microNutrients['vitaminC'], 60.0);
  });
}
