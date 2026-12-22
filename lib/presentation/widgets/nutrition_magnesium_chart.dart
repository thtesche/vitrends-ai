import 'package:material_ui/material_ui.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../domain/entities/daily_nutrition.dart';
import '../../core/theme/vitrends_theme.dart';

class NutritionMagnesiumChart extends StatelessWidget {
  final List<DailyNutrition> nutritionData;
  final double? targetValue;

  const NutritionMagnesiumChart({
    super.key,
    required this.nutritionData,
    this.targetValue,
  });

  @override
  Widget build(BuildContext context) {
    if (nutritionData.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context)!.noNutritionData));
    }

    final data = nutritionData.length > 30
        ? nutritionData.sublist(nutritionData.length - 30)
        : nutritionData;

    double maxY = 0;
    List<FlSpot> magnesiumSpots = [];

    for (int i = 0; i < data.length; i++) {
      final day = data[i];
      final magnesium = day.magnesium;
      if (magnesium > maxY) maxY = magnesium;
      magnesiumSpots.add(FlSpot(i.toDouble(), magnesium));
    }

    if (targetValue != null && targetValue! > maxY) {
      maxY = targetValue!;
    }

    // Add padding to top
    maxY = maxY * 1.2;
    if (maxY == 0) maxY = 500; // fallback if no data

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8.0, left: 8.0, bottom: 16.0),
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxY,
                minX: 0,
                maxX: (data.length - 1).toDouble() > 0
                    ? (data.length - 1).toDouble()
                    : 1,
                lineTouchData: const LineTouchData(enabled: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY > 500 ? 100 : 50,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.grey.withValues(alpha: 0.2),
                    strokeWidth: 1,
                  ),
                ),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    if (targetValue != null)
                      HorizontalLine(
                        y: targetValue!,
                        color: ViTrendsTheme.electricBlue.withValues(
                          alpha: 0.8,
                        ),
                        strokeWidth: 2,
                        dashArray: [5, 5],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          padding: const EdgeInsets.only(right: 0, bottom: 4),
                          style: const TextStyle(
                            color: ViTrendsTheme.electricBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                          labelResolver: (line) =>
                              'Soll: ${line.y.toStringAsFixed(0)}mg',
                        ),
                      ),
                  ],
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
                            "${value.toInt()} mg",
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
                  LineChartBarData(
                    spots: magnesiumSpots,
                    isCurved: true,
                    color: ViTrendsTheme.electricBlue,
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: ViTrendsTheme.electricBlue.withValues(alpha: 0.3),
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
