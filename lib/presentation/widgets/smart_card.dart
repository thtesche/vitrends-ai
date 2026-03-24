import 'package:flutter/material.dart';
import 'mini_trend_painter.dart';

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
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: accentColor.withValues(alpha: 0.3), width: 1),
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
                    lineColor: accentColor,
                    gradientColor: accentColor,
                    targetValue: targetValue,
                    targetTrendData: targetTrendData,
                    targetLineColor: Theme.of(context).dividerColor,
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
                      Icon(icon, color: accentColor, size: 20),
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
                    ],
                  ),

                  // AI Insight Snippet
                  if (aiInsightText.isNotEmpty)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12.0, bottom: 8.0),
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
                            maxLines: 4,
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
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    secondaryLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(
                        context,
                      ).textTheme.bodySmall?.color?.withValues(alpha: 0.5),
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
