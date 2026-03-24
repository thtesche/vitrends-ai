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
    final dbFile = File(p.join(dbDir, 'favorite_dishes.db'));
    if (await dbFile.exists()) {
      await dbFile.delete();
    }
    // Note: Database singleton _database is still cached in memory,
    // we need a way to reset it for clean tests if needed.
    // However, for this simple test it's fine.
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
}
