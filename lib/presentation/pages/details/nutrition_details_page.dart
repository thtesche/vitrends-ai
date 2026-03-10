import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/nutrition_provider.dart';
import '../../widgets/nutrition_stacked_area_chart.dart';
import '../../../../core/theme/vitrends_theme.dart';

class NutritionDetailsPage extends ConsumerWidget {
  const NutritionDetailsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nutritionDataAsync = ref.watch(nutritionDetailProvider);
    final insightAsync = ref.watch(nutritionMacroInsightProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nutrition Tracking (30 Tage)'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // AI Insight Card
                  Card(
                    color: ViTrendsTheme.electricBlue.withValues(alpha: 0.1),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: ViTrendsTheme.electricBlue.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(
                                Icons.psychology,
                                color: ViTrendsTheme.electricBlue,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Makro & Cardio Insight',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          insightAsync.when(
                            data: (insight) => Text(
                              insight ?? 'Keine Analyse verfügbar.',
                              style: const TextStyle(height: 1.4),
                            ),
                            loading: () => const Center(
                              child: Padding(
                                padding: EdgeInsets.all(8.0),
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            error: (e, _) => Text(
                              'Fehler bei der Analyse: \$e',
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    'Makronährstoff-Verteilung',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Chart Area (needs explicit height in scroll view)
                  SizedBox(
                    height: 400,
                    child: nutritionDataAsync.when(
                      data: (data) =>
                          NutritionStackedAreaChart(nutritionData: data),
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(
                        child: Text(
                          'Fehler beim Laden: \$e',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
