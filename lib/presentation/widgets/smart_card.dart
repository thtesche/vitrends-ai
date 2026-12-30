import 'package:material_ui/material_ui.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';

import 'mini_trend_painter.dart';
import 'sample_data_badge.dart';

class SmartCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String primaryValue;
  final String secondaryLabel;
  final List<double> trendData;
  final Color accentColor;
  final String aiInsightText;
  final double? targetValue;
  final List<double>? targetTrendData;
  final VoidCallback onTap;

  /// True when the values come from generated sample data instead of
  /// real measurements. The card is marked and visually muted.
  final bool isGenerated;

  /// True when the target trend is an estimate (fallback), not measured.
  final bool isTargetEstimated;

  /// Optionales Textlabel fuer das Ziel (z. B. "Ziel: 2980 kcal").
  final String? targetLabel;

  const SmartCard({
    super.key,
    required this.title,
    required this.icon,
    required this.primaryValue,
    required this.secondaryLabel,
    required this.trendData,
    required this.accentColor,
    required this.aiInsightText,
    this.targetValue,
    this.targetTrendData,
    this.isGenerated = false,
    this.isTargetEstimated = false,
    this.targetLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveAccent = isGenerated
        ? accentColor.withValues(alpha: 0.55)
        : accentColor;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: effectiveAccent.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Graph
            if (trendData.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 80, // Height of the mini graph
                child: CustomPaint(
                  painter: MiniTrendPainter(
                    dataPoints: trendData,
                    lineColor: effectiveAccent,
                    gradientColor: effectiveAccent,
                    targetValue: targetValue,
                    targetTrendData: targetTrendData,
                    targetLineColor: Theme.of(context).dividerColor,
                    dashed: isGenerated,
                  ),
                ),
              ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header (Icon + Title)
                  Row(
                    children: [
                      Icon(icon, color: effectiveAccent, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.bodyMedium?.color
                                ?.withValues(alpha: 0.9),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isGenerated) ...[
                        const SizedBox(width: 8),
                        const SampleDataBadge(),
                      ],
                    ],
                  ),

                  // AI Insight Snippet
                  if (aiInsightText.isNotEmpty)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2.0, bottom: 0.0),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            aiInsightText,
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.color
                                  ?.withValues(alpha: 0.8),
                              height: 1.3,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    )
                  else
                    const Spacer(),

                  // Main Values
                  Text(
                    primaryValue,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        secondaryLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).textTheme.bodySmall?.color
                              ?.withValues(alpha: 0.5),
                        ),
                      ),
                      if (targetLabel != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          targetLabel!,
                          style: TextStyle(
                            fontSize: 12,
                            color: effectiveAccent.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (isTargetEstimated)
                    Text(
                      AppLocalizations.of(context)!.targetEstimated,
                      style: TextStyle(
                        fontSize: 10,
                        color: Theme.of(context).textTheme.bodySmall?.color
                            ?.withValues(alpha: 0.5),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
