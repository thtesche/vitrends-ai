import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/eaten_meal.dart';
import 'heart_rate_provider.dart';
import 'health_permission_provider.dart';

/// Einzelne per Health Connect gespeicherte Mahlzeiten, neueste zuerst.
///
/// Analog zu nutritionProvider: Fehler (fehlende Berechtigungen) fuehren
/// zu einer leeren Liste statt zum Exception-State.
final mealLogProvider = FutureProvider<List<EatenMeal>>((ref) async {
  final healthSource = ref.watch(healthDataSourceProvider);

  final end = DateTime.now();
  final start = end.subtract(const Duration(days: 30));

  try {
    return await healthSource.getEatenMeals(start, end);
  } catch (e) {
    debugPrint("Error fetching meal log: $e");
    if (e.toString().contains('SecurityException') && ref.mounted) {
      ref.read(healthPermissionProvider.notifier).setOtherAppsAccess(false);
    }
    return [];
  }
});
