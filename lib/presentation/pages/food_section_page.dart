import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/nutrition_provider.dart';
import '../../core/theme/vitrends_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/smart_card.dart';

/// Bottom-Navigation "Essen": Wiederholung der Ernährungs-Kachel
/// (analog zum Dashboard) plus Kachel zur Liste der gegessenen Sachen.
class FoodSectionPage extends ConsumerWidget {
  const FoodSectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nutritionAsync = ref.watch(nutritionProvider);
    final nutritionInsightAsync = ref.watch(nutritionAiInsightProvider);
    final energyTargetAsync = ref.watch(dailyEnergyTargetProvider);
    final l10n = AppLocalizations.of(context)!;
    final energyTarget = energyTargetAsync.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.tabEssen,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(nutritionProvider);
            ref.invalidate(nutritionAiInsightProvider);
            await Future.delayed(const Duration(milliseconds: 500));
          },
          color: ViTrendsTheme.electricBlue,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              nutritionAsync.when(
                data: (nutritionData) {
                  final latestKcal = nutritionData.isNotEmpty
                      ? nutritionData.last.kcal.toInt().toString()
                      : '--';

                  final trendData = nutritionData.isNotEmpty
                      ? nutritionData.map((e) => e.kcal).toList()
                      : const <double>[];

                  final String insightText = nutritionInsightAsync.when(
                    data: (text) => text ?? l10n.noDataForAiInsight,
                    loading: () => l10n.analyzingNutrition,
                    error: (e, st) => l10n.analysisFailed,
                  );

                  return SizedBox(
                    height: 200,
                    child: SmartCard(
                      key: const ValueKey('food_nutrition_card'),
                      title: l10n.nutrition,
                      icon: Icons.restaurant,
                      primaryValue: latestKcal,
                      secondaryLabel: 'kcal',
                      trendData: trendData,
                      accentColor: Colors.orangeAccent,
                      aiInsightText: latestKcal == '--'
                          ? l10n.noData
                          : insightText,
                      targetValue: energyTarget,
                      targetLabel: energyTarget != null
                          ? l10n.energyTargetLabel(
                              energyTarget.toInt().toString(),
                            )
                          : null,
                      onTap: () => context.push('/nutrition'),
                    ),
                  );
                },
                loading: () => const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, st) => SizedBox(
                  height: 200,
                  child: SmartCard(
                    title: l10n.nutrition,
                    icon: Icons.restaurant,
                    primaryValue: l10n.error,
                    secondaryLabel: 'kcal',
                    trendData: const [],
                    accentColor: Colors.redAccent,
                    aiInsightText: l10n.loadFailed,
                    onTap: () {},
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                key: const ValueKey('food_list_card'),
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 2,
                child: InkWell(
                  onTap: () => context.push('/food-list'),
                  child: Container(
                    height: 96,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          ViTrendsTheme.mintGreen.withValues(alpha: 0.7),
                          ViTrendsTheme.electricBlue.withValues(alpha: 0.4),
                        ],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  l10n.foodListTitle,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  l10n.foodListSub,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.black.withValues(alpha: 0.6),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.list_alt, color: Colors.black54),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
