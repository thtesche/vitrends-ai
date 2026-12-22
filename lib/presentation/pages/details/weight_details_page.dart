import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/providers/body_provider.dart';
import '../../../core/providers/data_provenance.dart';
import '../../../presentation/widgets/sample_data_badge.dart';
import '../../../core/theme/vitrends_theme.dart';

class WeightDetailsPage extends ConsumerWidget {
  const WeightDetailsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.bodyDetails),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          _buildWeightChart(
            ref: ref,
            provider: bodyWeightDetailProvider,
            icon: Icons.scale,
            title: AppLocalizations.of(context)!.weight30Days,
          ),
          _buildWeightChart(
            ref: ref,
            provider: bodyWeightYearProvider,
            icon: Icons.timeline,
            title: AppLocalizations.of(context)!.weight12Months,
            monthly: true,
          ),
        ],
      ),
    );
  }

  Widget _buildWeightChart({
    required WidgetRef ref,
    required FutureProvider<VitalDataResult<List<BodyWeightData>>> provider,
    required IconData icon,
    required String title,
    bool monthly = false,
  }) {
    final weightAsync = ref.watch(provider);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Theme.of(ref.context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: Colors.tealAccent.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: weightAsync.when(
          loading: () => const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (err, stack) => SizedBox(
            height: 200,
            child: Center(
              child: Text(
                AppLocalizations.of(ref.context)!
                    .errorWithMessage(err.toString()),
              ),
            ),
          ),
          data: (result) {
            final data = result.data;
            final isGenerated = result.isGenerated;
            if (data.isEmpty) {
              return SizedBox(
                height: 200,
                child: Center(
                  child: Text(
                    AppLocalizations.of(ref.context)!.noDataAvailable,
                  ),
                ),
              );
            }

            final spots = data.asMap().entries.map((e) {
              return FlSpot(e.key.toDouble(), e.value.value);
            }).toList();

            final values = data.map((e) => e.value).toList();
            final minVal = values.fold(values.first, math.min) - 2;
            final maxVal = values.fold(values.first, math.max) + 2;

            // Calculate linear regression for the trend line
            final n = data.length;
            double sumX = 0;
            double sumY = 0;
            double sumXY = 0;
            double sumX2 = 0;

            for (int i = 0; i < n; i++) {
              sumX += i;
              sumY += data[i].value;
              sumXY += i * data[i].value;
              sumX2 += i * i;
            }

            final trendSpots = <FlSpot>[];
            if (n >= 2) {
              final denominator = n * sumX2 - sumX * sumX;
              if (denominator != 0) {
                final slope = (n * sumXY - sumX * sumY) / denominator;
                final intercept = (sumY - slope * sumX) / n;

                for (int i = 0; i < n; i++) {
                  trendSpots.add(FlSpot(i.toDouble(), slope * i + intercept));
                }
              }
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      color: isGenerated
                          ? Colors.grey
                          : ViTrendsTheme.mintGreen,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (isGenerated) const SampleDataBadge(),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 220,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Theme.of(ref.context).dividerColor
                                .withValues(alpha: 0.1),
                            strokeWidth: 1,
                          );
                        },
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
                            reservedSize: 22,
                            interval: monthly
                                ? 1
                                : (data.length > 20
                                      ? 10
                                      : (data.length > 7 ? 7 : 1)),
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 || index >= data.length) {
                                return const SizedBox.shrink();
                              }
                              final date = data[index].timestamp;
                              final label = monthly
                                  ? DateFormat.MMM(
                                      Localizations.localeOf(ref.context)
                                          .toString(),
                                    ).format(date)
                                  : '${date.day}.${date.month}.';
                              return Text(
                                label,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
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
                              return SideTitleWidget(
                                meta: meta,
                                child: Text(
                                  value.toStringAsFixed(0),
                                  style: const TextStyle(fontSize: 10),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        // Trend Line
                        LineChartBarData(
                          spots: trendSpots,
                          isCurved: false,
                          color: Colors.white.withValues(alpha: 0.5),
                          barWidth: 2,
                          isStrokeCapRound: true,
                          dashArray: [5, 5],
                          dotData: const FlDotData(show: false),
                        ),
                        // Actual Data Line
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          curveSmoothness: 0.35,
                          color: isGenerated ? Colors.grey : Colors.tealAccent,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dashArray: isGenerated ? [5, 5] : null,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: !isGenerated,
                            gradient: LinearGradient(
                              colors: [
                                Colors.tealAccent.withValues(alpha: 0.3),
                                Colors.tealAccent.withValues(alpha: 0.0),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                      minY: minVal,
                      maxY: maxVal,
                    ),
                  ),
                ),
                if (isGenerated) SampleDataNote(days: monthly ? 365 : 30),
              ],
            );
          },
        ),
      ),
    );
  }
}
