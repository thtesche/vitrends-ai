import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../core/providers/hrv_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/vitrends_theme.dart';

/// Typical RMSSD reference values per age decade (midpoint of the common
/// range, used only as a coarse orientation guide).
double? _ageReferenceHrv(int age) {
  if (age < 20) return 75.0; // extrapolated, above 20-29 range
  if (age <= 29) return (50 + 85) / 2;
  if (age <= 39) return (40 + 75) / 2;
  if (age <= 49) return (30 + 60) / 2;
  if (age <= 59) return (25 + 50) / 2;
  return (20 + 45) / 2; // 60+
}

class SleepHrvChart extends ConsumerWidget {
  final List<HrvDataPoint> data;

  const SleepHrvChart({super.key, required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (data.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)!.noHrvData,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    final points = data.length > 30 ? data.sublist(data.length - 30) : data;

    double maxY = points.map((e) => e.rmssd).reduce((a, b) => a > b ? a : b);
    double minY = points.map((e) => e.rmssd).reduce((a, b) => a < b ? a : b);

    // Personal baseline: average of the displayed (30-day) values.
    final baselineHrv =
        points.map((e) => e.rmssd).reduce((a, b) => a + b) / points.length;
    if (baselineHrv > maxY) maxY = baselineHrv;

    // Age-based reference line from the user's birth year in settings.
    final birthYear = ref.watch(settingsProvider).value?.birthYear ?? 1990;
    final age = DateTime.now().year - birthYear;
    final ageRefHrv = _ageReferenceHrv(age);
    if (ageRefHrv != null && ageRefHrv > maxY) maxY = ageRefHrv;
    if (ageRefHrv != null && ageRefHrv < minY) {
      minY = ageRefHrv.clamp(0, double.infinity);
    }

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
              // Personal baseline (30-day average) – solid amber line
              HorizontalLine(
                y: baselineHrv,
                color: Colors.amberAccent.withValues(alpha: 0.9),
                strokeWidth: 1.5,
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  padding: const EdgeInsets.only(right: 4, bottom: 4),
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  labelResolver: (_) =>
                      AppLocalizations.of(context)!
                          .baselineHrvLabel(baselineHrv.toStringAsFixed(1)),
                ),
              ),
              // Age-based reference – dashed green line
              if (ageRefHrv != null)
                HorizontalLine(
                  y: ageRefHrv,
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
                    labelResolver: (_) =>
                        AppLocalizations.of(context)!
                            .ageReferenceLabel(ageRefHrv.toStringAsFixed(0)),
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
