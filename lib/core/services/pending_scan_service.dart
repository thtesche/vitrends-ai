import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../data/datasources/favorite_dish_db.dart';
import 'app_log_service.dart';

class PendingScanService {
  final FavoriteDishDb _db = FavoriteDishDb();

  Future<PendingFoodScan> savePendingScan(String originalImagePath) async {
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

    final id = await _db.insertPendingScan(scan);

    AppLogService.instance.info(
      'FoodScanner',
      'Scan persistiert (id $id): $newPath',
    );

    return PendingFoodScan(
      id: id,
      imagePath: newPath,
      createdAt: scan.createdAt,
    );
  }

  /// Stellt sicher, dass ein Bild in dauerhaftem Speicher liegt und als
  /// pending Scan in der DB erfasst ist, bevor die KI-Analyse startet.
  /// So überlebt der Scan auch einen Prozess-Kill (Task weggewischt etc.).
  /// Idempotent: wenn [imagePath] schon die persistierte Kopie ist, passiert nichts.
  Future<PendingFoodScan?> persistScanIfNeeded(String imagePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    final pendingDir = p.join(appDir.path, 'pending_scans');
    if (p.dirname(imagePath) == pendingDir) {
      return null; // liegt schon dauerhaft
    }
    try {
      return await savePendingScan(imagePath);
    } catch (e, st) {
      AppLogService.instance.error('FoodScanner', e, st);
      return null;
    }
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
