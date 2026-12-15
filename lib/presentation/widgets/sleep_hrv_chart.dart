import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../core/providers/hrv_provider.dart';
import '../../core/theme/vitrends_theme.dart';

class SleepHrvChart extends StatelessWidget {
  final List<HrvDataPoint> data;

  const SleepHrvChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(
        child: Text(
          'Keine HRV-Daten vorhanden.\nBitte Samsung Health Daten importieren.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final points = data.length > 30 ? data.sublist(data.length - 30) : data;

    double maxY = points.map((e) => e.rmssd).reduce((a, b) => a > b ? a : b);
    double minY = points.map((e) => e.rmssd).reduce((a, b) => a < b ? a : b);

    // Typical healthy HRV range guide line at 50 ms
    const double guidelineHrv = 50.0;
    if (guidelineHrv > maxY) maxY = guidelineHrv;

    maxY = (maxY * 1.15).ceilToDouble();
    minY = (minY * 0.85).floorToDouble().clamp(0, double.infinity);

    final spots = points.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.rmssd);
    }).toList();

    final accentColor = ViTrendsTheme.electricBlue;

    return Padding(
      padding: const EdgeInsets.only(right: 8, left: 4, bottom: 8),
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          minX: 0,
          maxX: (points.length - 1).toDouble().clamp(1, double.infinity),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((s) {
                  final idx = s.x.toInt();
                  final label = idx < points.length
                      ? '${points[idx].date.day}.${points[idx].date.month}.'
                      : '';
                  return LineTooltipItem(
                    '$label\n${s.y.toStringAsFixed(1)} ms',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 10,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.grey.withValues(alpha: 0.2),
              strokeWidth: 1,
            ),
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: guidelineHrv,
                color: Colors.greenAccent.withValues(alpha: 0.8),
                strokeWidth: 1.5,
                dashArray: [5, 5],
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  padding: const EdgeInsets.only(right: 4, bottom: 4),
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  labelResolver: (_) => '50 ms',
                ),
              ),
            ],
          ),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: points.length > 20 ? 10 : (points.length > 7 ? 7 : 1),
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= points.length) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    space: 6,
                    child: Text(
                      '${points[idx].date.day}.${points[idx].date.month}.',
                      style: const TextStyle(fontSize: 9, color: Colors.grey),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 42,
                getTitlesWidget: (value, meta) {
                  if (value == minY) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      '${value.toInt()} ms',
                      style: const TextStyle(fontSize: 9, color: Colors.grey),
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
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.35,
              color: accentColor,
              barWidth: 2.5,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) =>
                    FlDotCirclePainter(
                      radius: 3,
                      color: accentColor,
                      strokeWidth: 0,
                      strokeColor: Colors.transparent,
                    ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: accentColor.withValues(alpha: 0.15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
