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
            return const Center(
              child: Text('Noch keine Favoriten gespeichert.'),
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
                              content: Text('${dish.name} gelöscht'),
                              backgroundColor: Colors.redAccent,
                              duration: const Duration(seconds: 4),
                              // material_ui lässt SnackBars mit Aktion
                              // standardmäßig bestehen (persist: true) und
                              // würde sie sonst nie automatisch ausblenden.
                              persist: false,
                              action: SnackBarAction(
                                label: 'Rückgängig',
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
                        '${dish.kcal.toInt()} kcal • ${dish.usageCount}x genutzt',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: ViTrendsTheme.electricBlue,
                            ),
                            tooltip: 'Bearbeiten',
                            onPressed: () =>
                                _showEditDialog(context, ref, dish),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.add_task,
                              color: ViTrendsTheme.electricBlue,
                            ),
                            tooltip: 'In Health speichern',
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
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
                                const SnackBar(
                                  content: Text('In Health gespeichert!'),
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
        error: (e, _) => Center(child: Text('Fehler: $e')),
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

    const microLabels = {
      'sugar': ('Zucker', 'g'),
      'dietaryFiber': ('Ballaststoffe', 'g'),
      'saturatedFat': ('Gesättigte Fette', 'g'),
      'monounsaturatedFat': ('Einfach ungesättigte Fette', 'g'),
      'polyunsaturatedFat': ('Mehrfach ungesättigte Fette', 'g'),
      'unsaturatedFat': ('Ungesättigte Fette', 'g'),
      'transFat': ('Transfettsäuren', 'g'),
      'cholesterol': ('Cholesterin', 'mg'),
      'sodium': ('Natrium', 'mg'),
      'calcium': ('Kalzium', 'mg'),
      'magnesium': ('Magnesium', 'mg'),
      'phosphorus': ('Phosphor', 'mg'),
      'potassium': ('Kalium', 'mg'),
      'iron': ('Eisen', 'mg'),
      'zinc': ('Zink', 'mg'),
      'copper': ('Kupfer', 'mg'),
      'manganese': ('Mangan', 'mg'),
      'selenium': ('Selen', 'µg'),
      'iodine': ('Jod', 'µg'),
      'chloride': ('Chlorid', 'mg'),
      'chromium': ('Chrom', 'µg'),
      'molybdenum': ('Molybdän', 'µg'),
      'vitaminA': ('Vitamin A', 'mg'),
      'vitaminC': ('Vitamin C', 'mg'),
      'vitaminD': ('Vitamin D', 'mg'),
      'vitaminE': ('Vitamin E', 'mg'),
      'vitaminK': ('Vitamin K', 'mg'),
      'vitaminB1': ('Vitamin B1 (Thiamin)', 'mg'),
      'vitaminB2': ('Vitamin B2 (Riboflavin)', 'mg'),
      'vitaminB3': ('Vitamin B3 (Niacin)', 'mg'),
      'vitaminB5': ('Vitamin B5 (Pantothensäure)', 'mg'),
      'vitaminB6': ('Vitamin B6', 'mg'),
      'biotin': ('Vitamin B7 (Biotin)', 'µg'),
      'folate': ('Folat', 'µg'),
      'vitaminB12': ('Vitamin B12', 'mg'),
      'caffeine': ('Koffein', 'mg'),
      'water': ('Wasser', 'ml'),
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
              title: const Text('Favorit bearbeiten'),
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
                          decoration: const InputDecoration(labelText: 'Name'),
                          validator: (v) => v!.isEmpty ? 'Pflichtfeld' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildMacroField(
                          context,
                          'Kalorien',
                          kcalController,
                          'kcal',
                          ViTrendsTheme.mintGreen,
                        ),
                        _buildMacroField(
                          context,
                          'Protein',
                          proteinController,
                          'g',
                          ViTrendsTheme.electricBlue,
                        ),
                        _buildMacroField(
                          context,
                          'Fett',
                          fatController,
                          'g',
                          Colors.orangeAccent,
                        ),
                        _buildMacroField(
                          context,
                          'Kohlenhydrate',
                          carbsController,
                          'g',
                          Colors.purpleAccent,
                        ),
                        const SizedBox(height: 24),
                        const Divider(),
                        const Text(
                          'Mikronährstoffe',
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
                  child: const Text('Abbrechen'),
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
                  child: const Text('Speichern'),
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
        validator: (v) => double.tryParse(v ?? '') == null ? 'Ungültig' : null,
      ),
    );
  }
}
