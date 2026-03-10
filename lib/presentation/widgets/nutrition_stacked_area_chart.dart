import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/entities/daily_nutrition.dart';

enum ChartMode { absolute, percentage }

class NutritionStackedAreaChart extends StatefulWidget {
  final List<DailyNutrition> nutritionData;

  const NutritionStackedAreaChart({super.key, required this.nutritionData});

  @override
  State<NutritionStackedAreaChart> createState() =>
      _NutritionStackedAreaChartState();
}

class _NutritionStackedAreaChartState extends State<NutritionStackedAreaChart> {
  ChartMode _currentMode = ChartMode.absolute;

  @override
  Widget build(BuildContext context) {
    if (widget.nutritionData.isEmpty) {
      return const Center(child: Text("Keine Ernährungsdaten vorhanden."));
    }

    // Colors
    const carbsColor = Colors.orangeAccent;
    const proteinColor = Colors.pinkAccent;
    const fatColor = Colors.lightBlueAccent;

    // We only take the last 30 items or less
    final data = widget.nutritionData.length > 30
        ? widget.nutritionData.sublist(widget.nutritionData.length - 30)
        : widget.nutritionData;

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
            segments: const [
              ButtonSegment(
                value: ChartMode.absolute,
                label: Text('Absolut (kcal)'),
              ),
              ButtonSegment(
                value: ChartMode.percentage,
                label: Text('Relativ (%)'),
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
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(color: carbsColor, label: 'Carbs'),
              SizedBox(width: 16),
              _LegendItem(color: proteinColor, label: 'Protein'),
              SizedBox(width: 16),
              _LegendItem(color: fatColor, label: 'Fett'),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Chart
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(
              right: 16.0,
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
                      color: carbsColor.withValues(alpha: 0.7),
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
                      color: proteinColor.withValues(alpha: 0.8),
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
                        alpha: 0.9,
                      ), // Highest opacity at bottom
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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
