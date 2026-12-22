import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/providers/heart_rate_provider.dart';
import '../../../core/providers/blood_pressure_provider.dart';
import '../../../core/providers/ai_insights_provider.dart';
import '../../../core/theme/vitrends_theme.dart';
import '../../../presentation/widgets/sample_data_badge.dart';

class CardioDetailsPage extends ConsumerStatefulWidget {
  const CardioDetailsPage({super.key});

  @override
  ConsumerState<CardioDetailsPage> createState() => _CardioDetailsPageState();
}

class _CardioDetailsPageState extends ConsumerState<CardioDetailsPage> {
  // Liste der angezeigten Kacheln/Diagramme
  final List<String> _cards = [
    'ai_insight',
    'resting_heart_rate',
    'blood_pressure',
  ];

  bool _isAiInsightExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.cardioDetails),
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
    } else if (id == 'resting_heart_rate') {
      return _buildRestingHeartRateChart(key: ValueKey(id));
    } else if (id == 'blood_pressure') {
      return _buildBloodPressureChart(key: ValueKey(id));
    }
    return SizedBox(key: ValueKey(id));
  }

  Widget _buildAiInsightCard({required Key key}) {
    final aiInsight = ref.watch(cardioAiInsightProvider);

    return aiInsight.when(
      data: (insight) {
        if (insight == null) return SizedBox.shrink(key: key);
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
        debugPrint("Error in Cardio AI Insight: $e");
        return SizedBox.shrink(key: key);
      },
    );
  }

  Widget _buildRestingHeartRateChart({required Key key}) {
    final heartRateData = ref.watch(heartRateDetailProvider);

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
        child: heartRateData.when(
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
          data: (result) {
            final data = result.data;
            final isGenerated = result.isGenerated;
            if (data.isEmpty) {
              return SizedBox(
                height: 200,
                child: Center(
                  child: Text(AppLocalizations.of(context)!.noDataAvailable),
                ),
              );
            }

            final spots = data.asMap().entries.map((e) {
              return FlSpot(e.key.toDouble(), e.value.value);
            }).toList();

            final values = data.map((e) => e.value).toList();
            final minVal = values.fold(values.first, math.min) - 5;
            final maxVal = values.fold(values.first, math.max) + 5;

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
              final slope =
                  (n * sumXY - sumX * sumY) / (n * sumX2 - sumX * sumX);
              final intercept = (sumY - slope * sumX) / n;

              for (int i = 0; i < n; i++) {
                trendSpots.add(FlSpot(i.toDouble(), slope * i + intercept));
              }
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.favorite,
                      color: isGenerated
                          ? Colors.grey
                          : ViTrendsTheme.mintGreen,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.restingHr30Days,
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
                            color: Theme.of(context).dividerColor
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
                            interval: data.length > 20
                                ? 10
                                : (data.length > 7 ? 7 : 1),
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 || index >= data.length) {
                                return const SizedBox.shrink();
                              }
                              final date = data[index].timestamp;
                              return Text(
                                '${date.day}.${date.month}.',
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
                                  '${value.toInt()}',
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
                          color: isGenerated
                              ? Colors.grey
                              : ViTrendsTheme.mintGreen,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dashArray: isGenerated ? [5, 5] : null,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: !isGenerated,
                            gradient: LinearGradient(
                              colors: [
                                ViTrendsTheme.mintGreen.withValues(alpha: 0.3),
                                ViTrendsTheme.mintGreen.withValues(alpha: 0.0),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                      minY: minVal < 40 ? 40 : minVal,
                      maxY: maxVal,
                    ),
                  ),
                ),
                if (isGenerated) const SampleDataNote(days: 30),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBloodPressureChart({required Key key}) {
    final bpDataAsync = ref.watch(bloodPressureDetailProvider);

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
        child: bpDataAsync.when(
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
          data: (result) {
            final data = result.data;
            final isGenerated = result.isGenerated;
            if (data.isEmpty) {
              return SizedBox(
                height: 200,
                child: Center(
                  child: Text(AppLocalizations.of(context)!.noDataAvailable),
                ),
              );
            }

            final sysSpots = data.asMap().entries.map((e) {
              return FlSpot(e.key.toDouble(), e.value.systolic);
            }).toList();

            final diaSpots = data.asMap().entries.map((e) {
              return FlSpot(e.key.toDouble(), e.value.diastolic);
            }).toList();

            final minVal =
                data.fold(
                  data.first.diastolic,
                  (prev, e) => math.min(prev, e.diastolic),
                ) -
                10;
            final maxVal =
                data.fold(
                  data.first.systolic,
                  (prev, e) => math.max(prev, e.systolic),
                ) +
                10;

            // Calculate linear regression for Systolic trend line
            final n = data.length;
            double sumX = 0;
            double sumSys = 0;
            double sumSysXY = 0;
            double sumX2 = 0;
            double sumDia = 0;
            double sumDiaXY = 0;

            for (int i = 0; i < n; i++) {
              sumX += i;
              sumX2 += i * i;

              sumSys += data[i].systolic;
              sumSysXY += i * data[i].systolic;

              sumDia += data[i].diastolic;
              sumDiaXY += i * data[i].diastolic;
            }

            final sysTrendSpots = <FlSpot>[];
            final diaTrendSpots = <FlSpot>[];

            if (n >= 2) {
              final denominator = n * sumX2 - sumX * sumX;
              if (denominator != 0) {
                final sysSlope = (n * sumSysXY - sumX * sumSys) / denominator;
                final sysIntercept = (sumSys - sysSlope * sumX) / n;

                final diaSlope = (n * sumDiaXY - sumX * sumDia) / denominator;
                final diaIntercept = (sumDia - diaSlope * sumX) / n;

                for (int i = 0; i < n; i++) {
                  sysTrendSpots.add(
                    FlSpot(i.toDouble(), sysSlope * i + sysIntercept),
                  );
                  diaTrendSpots.add(
                    FlSpot(i.toDouble(), diaSlope * i + diaIntercept),
                  );
                }
              }
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.bloodtype,
                      color: isGenerated
                          ? Colors.grey
                          : ViTrendsTheme.mintGreen,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.bloodPressure30Days,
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
                            color: Theme.of(context).dividerColor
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
                            interval: data.length > 20
                                ? 10
                                : (data.length > 7 ? 7 : 1),
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 || index >= data.length) {
                                return const SizedBox.shrink();
                              }
                              final date = data[index].timestamp;
                              return Text(
                                '${date.day}.${date.month}.',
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
                                  '${value.toInt()}',
                                  style: const TextStyle(fontSize: 10),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        // System Trend Line
                        LineChartBarData(
                          spots: sysTrendSpots,
                          isCurved: false,
                          color: Colors.white.withValues(alpha: 0.4),
                          barWidth: 2,
                          isStrokeCapRound: true,
                          dashArray: [5, 5],
                          dotData: const FlDotData(show: false),
                        ),
                        // Dia Trend Line
                        LineChartBarData(
                          spots: diaTrendSpots,
                          isCurved: false,
                          color: Colors.white.withValues(alpha: 0.4),
                          barWidth: 2,
                          isStrokeCapRound: true,
                          dashArray: [5, 5],
                          dotData: const FlDotData(show: false),
                        ),
                        // Systolic Line
                        LineChartBarData(
                          spots: sysSpots,
                          isCurved: true,
                          curveSmoothness: 0.35,
                          color: isGenerated
                              ? Colors.grey
                              : ViTrendsTheme.mintGreen,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dashArray: isGenerated ? [5, 5] : null,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: !isGenerated,
                            gradient: LinearGradient(
                              colors: [
                                ViTrendsTheme.mintGreen.withValues(alpha: 0.3),
                                ViTrendsTheme.mintGreen.withValues(alpha: 0.0),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                        // Diastolic Line
                        LineChartBarData(
                          spots: diaSpots,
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
                      minY: minVal < 40 ? 40 : minVal,
                      maxY: maxVal,
                    ),
                  ),
                ),
                if (isGenerated) const SampleDataNote(days: 30),
              ],
            );
          },
        ),
      ),
    );
  }
}
