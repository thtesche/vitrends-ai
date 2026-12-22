import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';

import '../../../../core/providers/nutrition_provider.dart';
import '../../widgets/nutrition_stacked_area_chart.dart';
import '../../widgets/nutrition_protein_chart.dart';
import '../../widgets/nutrition_magnesium_chart.dart';
import '../../widgets/nutrition_calcium_chart.dart';
import '../../widgets/nutrition_vitamin_d_chart.dart';
import '../../../../core/theme/vitrends_theme.dart';

class NutritionDetailsPage extends ConsumerStatefulWidget {
  const NutritionDetailsPage({super.key});

  @override
  ConsumerState<NutritionDetailsPage> createState() =>
      _NutritionDetailsPageState();
}

class _NutritionDetailsPageState extends ConsumerState<NutritionDetailsPage> {
  // Liste der angezeigten Kacheln/Diagramme
  final List<String> _cards = [
    'ai_insight',
    'nutrition_macros',
    'protein_intake',
    'magnesium_intake',
    'calcium_intake',
    'vitaminD_intake',
  ];

  bool _isAiInsightExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(nutritionDetailProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.nutritionAndLifestyle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ReorderableListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        onReorderItem: (int oldIndex, int newIndex) {
          setState(() {
            // newIndex is already adjusted for the item removed at oldIndex.
            final String item = _cards.removeAt(oldIndex);
            _cards.insert(newIndex, item);
          });
        },
        children: [
          for (int index = 0; index < _cards.length; index += 1)
            _buildCard(_cards[index], index),
        ],
      ),
    );
  }

  Widget _buildCard(String id, int index) {
    if (id == 'ai_insight') {
      return _buildAiInsightCard(key: ValueKey(id));
    } else if (id == 'nutrition_macros') {
      return _buildNutritionChartCard(key: ValueKey(id));
    } else if (id == 'protein_intake') {
      return _buildProteinChartCard(key: ValueKey(id));
    } else if (id == 'magnesium_intake') {
      return _buildMagnesiumChartCard(key: ValueKey(id));
    } else if (id == 'calcium_intake') {
      return _buildCalciumChartCard(key: ValueKey(id));
    } else if (id == 'vitaminD_intake') {
      return _buildVitaminDChartCard(key: ValueKey(id));
    }
    return SizedBox(key: ValueKey(id));
  }

  Widget _buildAiInsightCard({required Key key}) {
    final aiInsight = ref.watch(nutritionMacroInsightProvider);

    return aiInsight.when(
      data: (insight) {
        if (insight == null || insight.isEmpty) {
          return SizedBox.shrink(key: key);
        }
        return Card(
          key: key,
          margin: const EdgeInsets.only(bottom: 16),
          color: ViTrendsTheme.electricBlue.withValues(alpha: 0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: ViTrendsTheme.electricBlue.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.auto_awesome,
                  color: ViTrendsTheme.electricBlue,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.aiAnalysis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: ViTrendsTheme.electricBlue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        insight,
                        maxLines: _isAiInsightExpanded ? null : 4,
                        overflow: _isAiInsightExpanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, height: 1.4),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              _isAiInsightExpanded = !_isAiInsightExpanded;
                            });
                          },
                          child: Text(
                            _isAiInsightExpanded
                                ? AppLocalizations.of(context)!.showLess
                                : AppLocalizations.of(context)!.showMore,
                            style: const TextStyle(
                              color: ViTrendsTheme.mintGreen,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => Card(
        key: key,
        margin: const EdgeInsets.only(bottom: 16),
        color: Theme.of(context).cardTheme.color,
        child: const Padding(
          padding: EdgeInsets.all(24.0),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (e, st) {
        debugPrint("Error in Nutrition AI Insight: \$e");
        return SizedBox.shrink(key: key);
      },
    );
  }

  Widget _buildNutritionChartCard({required Key key}) {
    final nutritionDataAsync = ref.watch(nutritionDetailProvider);

    return Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 16),
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: ViTrendsTheme.mintGreen.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: nutritionDataAsync.when(
          loading: () => const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (err, stack) => SizedBox(
            height: 200,
            child: Center(
              child: Text(
                AppLocalizations.of(context)!.errorWithMessage(err.toString()),
              ),
            ),
          ),
          data: (data) {
            if (data.isEmpty) {
              return SizedBox(
                height: 200,
                child: Center(
                  child: Text(AppLocalizations.of(context)!.noDataAvailable),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.restaurant,
                      color: ViTrendsTheme.mintGreen,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(context)!.macros30Days,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 400,
                  child: NutritionStackedAreaChart(nutritionData: data),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProteinChartCard({required Key key}) {
    final nutritionDataAsync = ref.watch(nutritionDetailProvider);
    final proteinMinimumAsync = ref.watch(proteinMinimumTargetProvider);
    final minimumTarget = proteinMinimumAsync.value;

    return Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 16),
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: Colors.pinkAccent.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: nutritionDataAsync.when(
          loading: () => const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (err, stack) => SizedBox(
            height: 200,
            child: Center(
              child: Text(
                AppLocalizations.of(context)!.errorWithMessage(err.toString()),
              ),
            ),
          ),
          data: (data) {
            if (data.isEmpty) {
              return SizedBox(
                height: 200,
                child: Center(
                  child: Text(AppLocalizations.of(context)!.noDataAvailable),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.fitness_center,
                      color: Colors.pinkAccent,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(context)!.proteinIntake,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 300,
                  child: NutritionProteinChart(
                    nutritionData: data,
                    minimumTarget: minimumTarget,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMagnesiumChartCard({required Key key}) {
    final nutritionDataAsync = ref.watch(nutritionDetailProvider);
    final magnesiumTargetAsync = ref.watch(magnesiumTargetProvider);
    final targetValue = magnesiumTargetAsync.value;

    return Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 16),
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: ViTrendsTheme.electricBlue.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: nutritionDataAsync.when(
          loading: () => const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (err, stack) => SizedBox(
            height: 200,
            child: Center(
              child: Text(
                AppLocalizations.of(context)!.errorWithMessage(err.toString()),
              ),
            ),
          ),
          data: (data) {
            if (data.isEmpty) {
              return SizedBox(
                height: 200,
                child: Center(
                  child: Text(AppLocalizations.of(context)!.noDataAvailable),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.bolt,
                      color: ViTrendsTheme.electricBlue,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(context)!.magnesiumIntake,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 300,
                  child: NutritionMagnesiumChart(
                    nutritionData: data,
                    targetValue: targetValue,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCalciumChartCard({required Key key}) {
    final nutritionDataAsync = ref.watch(nutritionDetailProvider);
    final calciumTargetAsync = ref.watch(calciumTargetProvider);
    final targetValue = calciumTargetAsync.value;

    return Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 16),
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.amber.withValues(alpha: 0.3), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: nutritionDataAsync.when(
          loading: () => const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (err, stack) => SizedBox(
            height: 200,
            child: Center(
              child: Text(
                AppLocalizations.of(context)!.errorWithMessage(err.toString()),
              ),
            ),
          ),
          data: (data) {
            if (data.isEmpty) {
              return SizedBox(
                height: 200,
                child: Center(
                  child: Text(AppLocalizations.of(context)!.noDataAvailable),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.health_and_safety,
                      color: Colors.amber,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(context)!.calciumIntake,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 300,
                  child: NutritionCalciumChart(
                    nutritionData: data,
                    targetValue: targetValue,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildVitaminDChartCard({required Key key}) {
    final nutritionDataAsync = ref.watch(nutritionDetailProvider);
    final vitaminDTargetAsync = ref.watch(vitaminDTargetProvider);
    final targetValue = vitaminDTargetAsync.value;

    return Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 16),
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.orange.withValues(alpha: 0.3), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: nutritionDataAsync.when(
          loading: () => const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (err, stack) => SizedBox(
            height: 200,
            child: Center(
              child: Text(
                AppLocalizations.of(context)!.errorWithMessage(err.toString()),
              ),
            ),
          ),
          data: (data) {
            if (data.isEmpty) {
              return SizedBox(
                height: 200,
                child: Center(
                  child: Text(AppLocalizations.of(context)!.noDataAvailable),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.wb_sunny, color: Colors.orange, size: 20),
                    SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(context)!.vitaminDIntake,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 300,
                  child: NutritionVitaminDChart(
                    nutritionData: data,
                    targetValue: targetValue,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
