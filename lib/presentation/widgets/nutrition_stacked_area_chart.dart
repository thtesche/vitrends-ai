import 'package:material_ui/material_ui.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../domain/entities/daily_nutrition.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/ai_goal_provider.dart';
import '../../core/services/ai_goal_service.dart';

enum ChartMode { absolute, percentage }

class NutritionStackedAreaChart extends ConsumerStatefulWidget {
  final List<DailyNutrition> nutritionData;

  const NutritionStackedAreaChart({super.key, required this.nutritionData});

  @override
  ConsumerState<NutritionStackedAreaChart> createState() =>
      _NutritionStackedAreaChartState();
}

class _NutritionStackedAreaChartState
    extends ConsumerState<NutritionStackedAreaChart> {
  ChartMode _currentMode = ChartMode.percentage;

  @override
  Widget build(BuildContext context) {
    if (widget.nutritionData.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context)!.noNutritionData));
    }

    // Colors
    const carbsColor = Colors.orangeAccent;
    const proteinColor = Colors.pinkAccent;
    const fatColor = Colors.lightBlueAccent;

    // We only take the last 30 items or less
    final data = widget.nutritionData.length > 30
        ? widget.nutritionData.sublist(widget.nutritionData.length - 30)
        : widget.nutritionData;

    final macroGoalsAsync = ref.watch(macroGoalRangesProvider);

    double maxY = 0;

    // Generate Spots
    List<FlSpot> carbsSpots = [];
    List<FlSpot> proteinSpots = [];
    List<FlSpot> fatSpots = [];

    for (int i = 0; i < data.length; i++) {
      final day = data[i];

      // Stack order: Bottom=Fat, Middle=Fat+Protein, Top=Fat+Protein+Carbs
      // Convert everything to percentages if in percentage mode.
      double cFat = day.fat * 9.0; // roughly 9 kcal per g
      double cProtein = day.protein * 4.0; // roughly 4 kcal per g
      double cCarbs = day.carbs * 4.0; // roughly 4 kcal per g

      // Fallback if data provides kcal directly but no macros (unlikely, but safe)
      if (cFat == 0 && cProtein == 0 && cCarbs == 0 && day.kcal > 0) {
        cCarbs = day.kcal; // dump all into carbs to avoid crashing chart
      }

      double stackFat = cFat;
      double stackProtein = stackFat + cProtein;
      double stackCarbs = stackProtein + cCarbs;

      if (_currentMode == ChartMode.percentage) {
        double total = stackCarbs > 0 ? stackCarbs : 1; // avoid div by 0
        stackFat = (stackFat / total) * 100;
        stackProtein = (stackProtein / total) * 100;
        stackCarbs = 100;
      }

      if (stackCarbs > maxY) maxY = stackCarbs;

      fatSpots.add(FlSpot(i.toDouble(), stackFat));
      proteinSpots.add(FlSpot(i.toDouble(), stackProtein));
      carbsSpots.add(FlSpot(i.toDouble(), stackCarbs));
    }

    // Calculate averages over the shown period
    double totalCarbsAbs = 0;
    double totalProteinAbs = 0;
    double totalFatAbs = 0;

    for (final day in data) {
      double cFat = day.fat * 9.0;
      double cProtein = day.protein * 4.0;
      double cCarbs = day.carbs * 4.0;
      if (cFat == 0 && cProtein == 0 && cCarbs == 0 && day.kcal > 0) {
        cCarbs = day.kcal;
      }
      totalCarbsAbs += cCarbs;
      totalProteinAbs += cProtein;
      totalFatAbs += cFat;
    }

    final overallTotal = totalCarbsAbs + totalProteinAbs + totalFatAbs;
    final avgCarbsPct = overallTotal > 0
        ? (totalCarbsAbs / overallTotal) * 100
        : 0.0;
    final avgProteinPct = overallTotal > 0
        ? (totalProteinAbs / overallTotal) * 100
        : 0.0;
    final avgFatPct = overallTotal > 0
        ? (totalFatAbs / overallTotal) * 100
        : 0.0;

    if (_currentMode == ChartMode.percentage) {
      maxY = 100;
    } else {
      // Add a bit of padding to the top
      maxY = maxY * 1.1;
      if (maxY == 0) maxY = 2000;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mode Toggle
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SegmentedButton<ChartMode>(
            segments: [
              ButtonSegment(
                value: ChartMode.percentage,
                label: Text(AppLocalizations.of(context)!.relativeMode),
              ),
              ButtonSegment(
                value: ChartMode.absolute,
                label: Text(AppLocalizations.of(context)!.absoluteMode),
              ),
            ],
            selected: {_currentMode},
            onSelectionChanged: (Set<ChartMode> newSelection) {
              setState(() {
                _currentMode = newSelection.first;
              });
            },
          ),
        ),
        const SizedBox(height: 24),

        // Legend
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(
                color: carbsColor,
                label: AppLocalizations.of(context)!.carbs,
              ),
              const SizedBox(width: 16),
              _LegendItem(
                color: proteinColor,
                label: AppLocalizations.of(context)!.protein,
              ),
              const SizedBox(width: 16),
              _LegendItem(
                color: fatColor,
                label: AppLocalizations.of(context)!.fat,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Chart area and right column
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                    right: 8.0,
                    left: 8.0,
                    bottom: 16.0,
                  ),
                  child: LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: maxY,
                      minX: 0,
                      maxX: (data.length - 1).toDouble() > 0
                          ? (data.length - 1).toDouble()
                          : 1,
                      lineTouchData: const LineTouchData(enabled: false),
                      gridData: const FlGridData(show: false),
                      rangeAnnotations: _buildRangeAnnotations(
                        _currentMode,
                        macroGoalsAsync,
                        fatColor,
                        proteinColor,
                        carbsColor,
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: data.length > 20
                                ? 10
                                : (data.length > 7 ? 7 : 1),
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 || index >= data.length) {
                                return const SizedBox.shrink();
                              }
                              return SideTitleWidget(
                                meta: meta,
                                space: 8,
                                child: Text(
                                  "${data[index].date.day}.${data[index].date.month}.",
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 45,
                            getTitlesWidget: (value, meta) {
                              if (value == 0) return const SizedBox.shrink();

                              return SideTitleWidget(
                                meta: meta,
                                child: Text(
                                  _currentMode == ChartMode.percentage
                                      ? "${value.toInt()}%"
                                      : "${value.toInt()}",
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: const Border(
                          bottom: BorderSide(color: Colors.grey, width: 1),
                          left: BorderSide(color: Colors.grey, width: 1),
                        ),
                      ),
                      lineBarsData: [
                        // Top layer (Carbs)
                        LineChartBarData(
                          spots: carbsSpots,
                          isCurved: true,
                          color: carbsColor,
                          barWidth: 2,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: carbsColor.withValues(
                              alpha: _currentMode == ChartMode.percentage
                                  ? 0.2
                                  : 0.7,
                            ),
                          ),
                        ),
                        // Middle layer (Protein)
                        LineChartBarData(
                          spots: proteinSpots,
                          isCurved: true,
                          color: proteinColor,
                          barWidth: 2,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: proteinColor.withValues(
                              alpha: _currentMode == ChartMode.percentage
                                  ? 0.3
                                  : 0.8,
                            ),
                          ),
                        ),
                        // Bottom layer (Fat)
                        LineChartBarData(
                          spots: fatSpots,
                          isCurved: true,
                          color: fatColor,
                          barWidth: 2,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: fatColor.withValues(
                              alpha: _currentMode == ChartMode.percentage
                                  ? 0.4
                                  : 0.9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_currentMode == ChartMode.percentage)
                macroGoalsAsync.when(
                  data: (goals) {
                    final targetFat = (goals.minFatPct + goals.maxFatPct) / 2;
                    final targetProtein =
                        (goals.minProteinPct + goals.maxProteinPct) / 2;
                    final targetCarbs =
                        (goals.minCarbsPct + goals.maxCarbsPct) / 2;

                    final total = targetFat + targetProtein + targetCarbs;
                    final idealFat = (targetFat / total) * 100;
                    final idealProtein = (targetProtein / total) * 100;
                    final idealCarbs = (targetCarbs / total) * 100;

                    final diffFat = avgFatPct - idealFat;
                    final diffProtein = avgProteinPct - idealProtein;
                    final diffCarbs = avgCarbsPct - idealCarbs;

                    String sign(double val) => val > 0 ? "+" : "";

                    return Padding(
                      padding: const EdgeInsets.only(
                        right: 16.0,
                        bottom: 46.0,
                        top: 0.0,
                      ), // 46 aligns with bottom Titles
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            "\n\n${sign(diffCarbs)}${diffCarbs.toStringAsFixed(1)}%",
                            style: const TextStyle(
                              color: carbsColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            "${sign(diffProtein)}${diffProtein.toStringAsFixed(1)}%",
                            style: const TextStyle(
                              color: proteinColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            "${sign(diffFat)}${diffFat.toStringAsFixed(1)}%\n\n",
                            style: const TextStyle(
                              color: fatColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  loading: () => const SizedBox(width: 48),
                  error: (e, st) => const SizedBox(width: 48),
                ),
            ], // end Row children
          ), // end Row
        ), // end outer Expanded
      ], // end top Column children
    ); // end top Column
  } // end build method

  RangeAnnotations? _buildRangeAnnotations(
    ChartMode mode,
    AsyncValue<MacroGoalRanges> macroGoalsAsync,
    Color fatColor,
    Color proteinColor,
    Color carbsColor,
  ) {
    if (mode != ChartMode.percentage) return null;

    return macroGoalsAsync.when(
      data: (goals) {
        // Calculate the ideal percentage thresholds based on the goals.
        // We take the mean of the goal ranges to get the optimal average values.
        final targetFat = (goals.minFatPct + goals.maxFatPct) / 2;
        final targetProtein = (goals.minProteinPct + goals.maxProteinPct) / 2;
        final targetCarbs = (goals.minCarbsPct + goals.maxCarbsPct) / 2;

        final total = targetFat + targetProtein + targetCarbs;

        // Normalize to 100% if the sum of the means does not equal exactly 100
        final fatZoneEnd = (targetFat / total) * 100;
        final proteinZoneEnd = fatZoneEnd + ((targetProtein / total) * 100);

        return RangeAnnotations(
          horizontalRangeAnnotations: [
            // Fat Zone (Bottom)
            HorizontalRangeAnnotation(
              y1: 0,
              y2: fatZoneEnd,
              color: fatColor.withValues(alpha: 0.35),
            ),
            // Protein Zone (Middle)
            HorizontalRangeAnnotation(
              y1: fatZoneEnd,
              y2: proteinZoneEnd,
              color: proteinColor.withValues(alpha: 0.35),
            ),
            // Carbs Zone (Oben)
            HorizontalRangeAnnotation(
              y1: proteinZoneEnd,
              y2: 100,
              color: carbsColor.withValues(alpha: 0.35),
            ),
          ],
        );
      },
      loading: () {
        // Fallback during loading (should be done almost immediately,
        // but serves as a hot-reload safeguard).
        return RangeAnnotations(
          horizontalRangeAnnotations: [
            HorizontalRangeAnnotation(
              y1: 0,
              y2: 30,
              color: fatColor.withValues(alpha: 0.35),
            ),
            HorizontalRangeAnnotation(
              y1: 30,
              y2: 50,
              color: proteinColor.withValues(alpha: 0.35),
            ),
            HorizontalRangeAnnotation(
              y1: 50,
              y2: 100,
              color: carbsColor.withValues(alpha: 0.35),
            ),
          ],
        );
      },
      error: (e, st) => null,
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ],
    );
  }
}
