import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/pending_scan_service.dart';
import '../../data/datasources/favorite_dish_db.dart';

final pendingScanServiceProvider = Provider<PendingScanService>((ref) {
  return PendingScanService();
});

final pendingScansProvider = FutureProvider<List<PendingFoodScan>>((ref) async {
  final service = ref.watch(pendingScanServiceProvider);
  return await service.getPendingScans();
});
