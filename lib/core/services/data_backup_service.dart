import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../data/datasources/favorite_dish_db.dart';

/// Export/Import der Nutzerdaten als einzelne JSON-Datei.
///
/// Hintergrund: Debug- und Release-Build haben unterschiedliche
/// Signituren – beim Flavorenwechsel wird die App-Datenbank vom System
/// verworfen. Mit diesem Backup (Favoriten inkl. Bilder als Base64)
/// überleben die Daten jeden Reinstall/Wechsel.
class DataBackupService {
  static const int _formatVersion = 1;

  final FavoriteDishDb _db = FavoriteDishDb();

  Future<File> exportBackup() async {
    final dishes = await _db.getAllDishes();

    final entries = <Map<String, dynamic>>[];
    for (final d in dishes) {
      String? imageBase64;
      if (d.imagePath != null) {
        final file = File(d.imagePath!);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          imageBase64 = base64Encode(bytes);
        }
      }
      entries.add({...d.toMap(), 'image_base64': imageBase64});
    }

    final payload = {
      'app': 'vitrends_ai',
      'version': _formatVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'favoriteDishes': entries,
    };

    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .substring(0, 19);
    final file = File(p.join(dir.path, 'vitrends_backup_$stamp.json'));
    await file.writeAsString(jsonEncode(payload));
    return file;
  }

  static const MethodChannel _downloadsChannel = MethodChannel(
    'vitrends_ai/health_settings',
  );

  /// Kopiert eine Datei in den öffentlichen Downloads-Ordner
  /// (Downloads/ViTrends, Android MediaStore – keine Berechtigung nötig)
  /// und gibt den Speicherort zurück. Auf anderen Plattformen wird die
  /// Datei unverändert zurückgegeben.
  static Future<String> saveToPublicDownloads(File file) async {
    if (!Platform.isAndroid) return file.path;
    final uri = await _downloadsChannel.invokeMethod<String>(
      'saveToDownloads',
      {'path': file.path},
    );
    if (uri == null) {
      throw const FileSystemException('Speichern in Downloads fehlgeschlagen');
    }
    return 'Downloads/ViTrends/${p.basename(file.path)}';
  }

  /// Importiert ein Export-Backup. Dish-Namen werden gegen existing
  /// Einträge geprüft (keine Dubletten). Gibt die Anzahl neu importierter
  /// Gerichte zurück.
  Future<int> importBackup(String filePath) async {
    final raw = await File(filePath).readAsString();
    final payload = jsonDecode(raw) as Map<String, dynamic>;
    if (payload['app'] != 'vitrends_ai') {
      throw FormatException('Keine ViTrends-Backup-Datei');
    }

    final existing = await _db.getAllDishes();
    final existingNames = existing.map((d) => d.name).toSet();

    final dishesDir = Directory(
      p.join(
        (await getApplicationDocumentsDirectory()).path,
        'favorite_dishes',
      ),
    );
    if (!await dishesDir.exists()) {
      await dishesDir.create(recursive: true);
    }

    final list = (payload['favoriteDishes'] as List<dynamic>? ?? []);
    var imported = 0;
    for (final e in list) {
      final map = Map<String, dynamic>.from(e as Map);
      final dish = FavoriteDish.fromMap(map);
      if (existingNames.contains(dish.name)) continue;

      // Bild aus Base64 wiederherstellen (Pfad ist geräte-spezifisch).
      String? imagePath;
      final b64 = map['image_base64'] as String?;
      if (b64 != null && b64.isNotEmpty) {
        final fileName =
            'dish_${DateTime.now().millisecondsSinceEpoch}_$imported.jpg';
        imagePath = p.join(dishesDir.path, fileName);
        await File(imagePath).writeAsBytes(base64Decode(b64));
      }

      await _db.insertDish(
        FavoriteDish(
          name: dish.name,
          kcal: dish.kcal,
          protein: dish.protein,
          fat: dish.fat,
          carbs: dish.carbs,
          microNutrients: dish.microNutrients,
          usageCount: dish.usageCount,
          imagePath: imagePath,
          createdAt: dish.createdAt,
        ),
      );
      imported++;
    }
    return imported;
  }
}
