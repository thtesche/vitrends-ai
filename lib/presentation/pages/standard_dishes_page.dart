import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/vitrends_theme.dart';
import '../../core/services/standard_dish_service.dart';
import '../../data/datasources/standard_dish_db.dart';
import '../../data/datasources/local_health_datasource.dart';

final standardDishesProvider = FutureProvider.autoDispose<List<StandardDish>>((
  ref,
) async {
  final service = StandardDishService();
  return await service.getStandardDishes();
});

class StandardDishesPage extends ConsumerWidget {
  const StandardDishesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dishesAsync = ref.watch(standardDishesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Standardgerichte'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: dishesAsync.when(
        data: (dishes) {
          if (dishes.isEmpty) {
            return const Center(
              child: Text('Noch keine Standardgerichte gespeichert.'),
            );
          }

          return SafeArea(
            top: false,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              itemCount: dishes.length,
              itemBuilder: (context, index) {
                final dish = dishes[index];
                return Dismissible(
                  key: ValueKey(dish.id ?? dish.name),
                  direction: DismissDirection.endToStart,
                  onDismissed: (direction) async {
                    final service = StandardDishService();
                    // 1. Delete from DB but keep the image file for now
                    await service.deleteDish(dish, deleteFile: false);
                    ref.invalidate(standardDishesProvider);

                    if (context.mounted) {
                      final snackBarController = ScaffoldMessenger.of(context)
                          .showSnackBar(
                            SnackBar(
                              content: Text('${dish.name} gelöscht'),
                              backgroundColor: Colors.redAccent,
                              duration: const Duration(seconds: 4),
                              action: SnackBarAction(
                                label: 'Rückgängig',
                                textColor: Colors.white,
                                onPressed: () async {
                                  // 2. Restore dish to DB
                                  await service.addDish(dish);
                                  ref.invalidate(standardDishesProvider);
                                },
                              ),
                            ),
                          );

                      // 3. Delayed cleanup: Delete image only if SnackBar wasn't closed by 'Undo' action
                      snackBarController.closed.then((reason) {
                        if (reason != SnackBarClosedReason.action) {
                          service.deleteImageFile(dish.imagePath);
                        }
                      });
                    }
                  },
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: dish.imagePath != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(dish.imagePath!),
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.restaurant),
                            ),
                      title: Text(
                        dish.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${dish.kcal.toInt()} kcal • ${dish.usageCount}x genutzt',
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.add_task,
                          color: ViTrendsTheme.electricBlue,
                        ),
                        tooltip: 'In Health speichern',
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final healthData = LocalHealthDataSource();
                          final dishService = StandardDishService();

                          final nutritionResult = dish.toNutritionResult();
                          await healthData.saveNutritionData(nutritionResult);

                          // Record water intake if found
                          if (nutritionResult.water != null &&
                              nutritionResult.water! > 0) {
                            await healthData.recordWaterIntake(
                              nutritionResult.water! / 1000.0,
                            );
                          }

                          if (dish.id != null) {
                            await dishService.logUsage(dish.id!);
                            ref.invalidate(standardDishesProvider);
                          }

                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('In Health gespeichert!'),
                              backgroundColor: ViTrendsTheme.mintGreen,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Fehler: $e')),
      ),
    );
  }
}
