import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../data/datasources/favorite_dish_db.dart';

class PendingScanService {
  final FavoriteDishDb _db = FavoriteDishDb();

  Future<int> savePendingScan(String originalImagePath) async {
    // 1. Copy image to permanent local storage (to avoid temp file deletion)
    final appDir = await getApplicationDocumentsDirectory();
    final pendingDir = Directory(p.join(appDir.path, 'pending_scans'));
    if (!await pendingDir.exists()) {
      await pendingDir.create(recursive: true);
    }

    final fileName = 'pending_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final newPath = p.join(pendingDir.path, fileName);

    // Copy the file
    await File(originalImagePath).copy(newPath);

    // 2. Insert into DB
    final scan = PendingFoodScan(imagePath: newPath, createdAt: DateTime.now());

    return await _db.insertPendingScan(scan);
  }

  Future<List<PendingFoodScan>> getPendingScans() async {
    return await _db.getPendingScans();
  }

  Future<void> deletePendingScan(PendingFoodScan scan) async {
    if (scan.id != null) {
      await _db.deletePendingScan(scan.id!);

      // Delete the file
      final file = File(scan.imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
