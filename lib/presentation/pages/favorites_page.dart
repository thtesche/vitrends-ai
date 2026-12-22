import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/vitrends_theme.dart';
import '../../core/services/favorite_dish_service.dart';
import '../../data/datasources/favorite_dish_db.dart';
import '../../core/providers/heart_rate_provider.dart';
import '../../l10n/app_localizations.dart';

final favoriteDishesProvider = FutureProvider.autoDispose<List<FavoriteDish>>((
  ref,
) async {
  final service = FavoriteDishService();
  return await service.getFavoriteDishes();
});

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dishesAsync = ref.watch(favoriteDishesProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.favoritesTitle),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: dishesAsync.when(
        data: (dishes) {
          if (dishes.isEmpty) {
            return Center(
              child: Text(AppLocalizations.of(context)!.noFavoritesYet),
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
                    final service = FavoriteDishService();
                    await service.deleteDish(dish, deleteFile: false);
                    ref.invalidate(favoriteDishesProvider);

                    if (context.mounted) {
                      final snackBarController = ScaffoldMessenger.of(context)
                          .showSnackBar(
                            SnackBar(
                              content: Text(
                                AppLocalizations.of(context)!
                                    .dishDeleted(dish.name),
                              ),
                              backgroundColor: Colors.redAccent,
                              duration: const Duration(seconds: 4),
                              // material_ui lässt SnackBars mit Aktion
                              // standardmäßig bestehen (persist: true) und
                              // würde sie sonst nie automatisch ausblenden.
                              persist: false,
                              action: SnackBarAction(
                                label: AppLocalizations.of(context)!.undo,
                                textColor: Colors.white,
                                onPressed: () async {
                                  await service.addDish(dish);
                                  ref.invalidate(favoriteDishesProvider);
                                },
                              ),
                            ),
                          );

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
                        AppLocalizations.of(context)!.dishUsage(
                          dish.kcal.toInt().toString(),
                          dish.usageCount.toString(),
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: ViTrendsTheme.electricBlue,
                            ),
                            tooltip: AppLocalizations.of(context)!.edit,
                            onPressed: () =>
                                _showEditDialog(context, ref, dish),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.add_task,
                              color: ViTrendsTheme.electricBlue,
                            ),
                            tooltip: AppLocalizations.of(context)!.saveToHealth,
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final l10n = AppLocalizations.of(context)!;
                              final healthData = ref.read(
                                healthDataSourceProvider,
                              );
                              final dishService = FavoriteDishService();

                              final nutritionResult = dish.toNutritionResult();
                              await healthData.saveNutritionData(
                                nutritionResult,
                              );

                              if (nutritionResult.water != null &&
                                  nutritionResult.water! > 0) {
                                await healthData.recordWaterIntake(
                                  nutritionResult.water! / 1000.0,
                                );
                              }

                              if (dish.id != null) {
                                await dishService.logUsage(dish.id!);
                                ref.invalidate(favoriteDishesProvider);
                              }

                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(l10n.foodScannerSavedToHealth),
                                  backgroundColor: ViTrendsTheme.mintGreen,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text(
            AppLocalizations.of(context)!.errorWithMessage(e.toString()),
          ),
        ),
      ),
    );
  }

  Future<void> _showEditDialog(
    BuildContext context,
    WidgetRef ref,
    FavoriteDish dish,
  ) async {
    final nameController = TextEditingController(text: dish.name);
    final kcalController = TextEditingController(text: dish.kcal.toString());
    final proteinController = TextEditingController(
      text: dish.protein.toString(),
    );
    final fatController = TextEditingController(text: dish.fat.toString());
    final carbsController = TextEditingController(text: dish.carbs.toString());

    // Micros mapping
    final currentMicros = Map<String, double?>.from(dish.microNutrients);
    final microControllers = <String, TextEditingController>{};

    final l10n = AppLocalizations.of(context)!;
    final microLabels = <String, (String, String)>{
      'sugar': (l10n.sugarLabel, 'g'),
      'dietaryFiber': (l10n.dietaryFiberLabel, 'g'),
      'saturatedFat': (l10n.saturatedFatLabel, 'g'),
      'monounsaturatedFat': (l10n.monounsaturatedFatLabel, 'g'),
      'polyunsaturatedFat': (l10n.polyunsaturatedFatLabel, 'g'),
      'unsaturatedFat': (l10n.unsaturatedFatLabel, 'g'),
      'transFat': (l10n.transFatLabel, 'g'),
      'cholesterol': (l10n.cholesterolLabel, 'mg'),
      'sodium': (l10n.sodiumLabel, 'mg'),
      'calcium': (l10n.calciumLabel, 'mg'),
      'magnesium': (l10n.magnesiumLabel, 'mg'),
      'phosphorus': (l10n.phosphorusLabel, 'mg'),
      'potassium': (l10n.potassiumLabel, 'mg'),
      'iron': (l10n.ironLabel, 'mg'),
      'zinc': (l10n.zincLabel, 'mg'),
      'copper': (l10n.copperLabel, 'mg'),
      'manganese': (l10n.manganeseLabel, 'mg'),
      'selenium': (l10n.seleniumLabel, 'µg'),
      'iodine': (l10n.iodineLabel, 'µg'),
      'chloride': (l10n.chlorideLabel, 'mg'),
      'chromium': (l10n.chromiumLabel, 'µg'),
      'molybdenum': (l10n.molybdenumLabel, 'µg'),
      'vitaminA': (l10n.vitaminALabel, 'mg'),
      'vitaminC': (l10n.vitaminCLabel, 'mg'),
      'vitaminD': (l10n.vitaminDLabel, 'mg'),
      'vitaminE': (l10n.vitaminELabel, 'mg'),
      'vitaminK': (l10n.vitaminKLabel, 'mg'),
      'vitaminB1': (l10n.vitaminB1Label, 'mg'),
      'vitaminB2': (l10n.vitaminB2Label, 'mg'),
      'vitaminB3': (l10n.vitaminB3Label, 'mg'),
      'vitaminB5': (l10n.vitaminB5Label, 'mg'),
      'vitaminB6': (l10n.vitaminB6Label, 'mg'),
      'biotin': (l10n.biotinLabel, 'µg'),
      'folate': (l10n.folateLabel, 'µg'),
      'vitaminB12': (l10n.vitaminB12Label, 'mg'),
      'caffeine': (l10n.caffeineLabel, 'mg'),
      'water': (l10n.water, 'ml'),
    };

    for (final key in microLabels.keys) {
      microControllers[key] = TextEditingController(
        text: (currentMicros[key] ?? 0.0).toString(),
      );
    }

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(AppLocalizations.of(context)!.editFavoriteTitle),
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 0.9,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context)!.nameLabel,
                          ),
                          validator: (v) => v!.isEmpty
                              ? AppLocalizations.of(context)!.requiredField
                              : null,
                        ),
                        const SizedBox(height: 16),
                        _buildMacroField(
                          context,
                          AppLocalizations.of(context)!.calories,
                          kcalController,
                          'kcal',
                          ViTrendsTheme.mintGreen,
                        ),
                        _buildMacroField(
                          context,
                          AppLocalizations.of(context)!.protein,
                          proteinController,
                          'g',
                          ViTrendsTheme.electricBlue,
                        ),
                        _buildMacroField(
                          context,
                          AppLocalizations.of(context)!.fat,
                          fatController,
                          'g',
                          Colors.orangeAccent,
                        ),
                        _buildMacroField(
                          context,
                          AppLocalizations.of(context)!.carbs,
                          carbsController,
                          'g',
                          Colors.purpleAccent,
                        ),
                        const SizedBox(height: 24),
                        const Divider(),
                        Text(
                          AppLocalizations.of(context)!.micronutrients,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        ...microLabels.entries.map((entry) {
                          final key = entry.key;
                          final (label, unit) = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: TextFormField(
                              controller: microControllers[key],
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              style: TextStyle(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color,
                              ),
                              decoration: InputDecoration(
                                labelText: '$label ($unit)',
                                isDense: true,
                                labelStyle: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.color
                                      ?.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppLocalizations.of(context)!.cancel),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final updatedDish = FavoriteDish(
                        id: dish.id,
                        name: nameController.text,
                        kcal: double.parse(kcalController.text),
                        protein: double.parse(proteinController.text),
                        fat: double.parse(fatController.text),
                        carbs: double.parse(carbsController.text),
                        microNutrients: {
                          for (var key in microControllers.keys)
                            key:
                                double.tryParse(microControllers[key]!.text) ??
                                0.0,
                        },
                        usageCount: dish.usageCount,
                        imagePath: dish.imagePath,
                        createdAt: dish.createdAt,
                      );

                      final service = FavoriteDishService();
                      await service.updateDish(updatedDish);
                      ref.invalidate(favoriteDishesProvider);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  child: Text(AppLocalizations.of(context)!.save),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildMacroField(
    BuildContext context,
    String label,
    TextEditingController controller,
    String unit,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
        decoration: InputDecoration(
          labelText: '$label ($unit)',
          prefixIcon: Icon(Icons.circle, size: 12, color: color),
          isDense: true,
          labelStyle: TextStyle(
            color: Theme.of(context).textTheme.bodySmall?.color
                ?.withValues(alpha: 0.7),
          ),
        ),
        validator: (v) => double.tryParse(v ?? '') == null
            ? AppLocalizations.of(context)!.invalidInput
            : null,
      ),
    );
  }
}
