import 'package:material_ui/material_ui.dart';

class MiniTrendPainter extends CustomPainter {
  final List<double> dataPoints;
  final Color lineColor;
  final Color gradientColor;
  final double? targetValue;
  final Color? targetLineColor;
  final List<double>? targetTrendData;

  /// When true, the trend is drawn dashed and without fill so generated
  /// sample data is visually distinct from real measurements.
  final bool dashed;

  MiniTrendPainter({
    required this.dataPoints,
    required this.lineColor,
    required this.gradientColor,
    this.targetValue,
    this.targetLineColor,
    this.targetTrendData,
    this.dashed = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final path = Path();
    final fillPath = Path();

    // Check if we need to expand the dynamic range to include the target value
    var maxVal = dataPoints.reduce((curr, next) => curr > next ? curr : next);
    var minVal = dataPoints.reduce((curr, next) => curr < next ? curr : next);

    if (targetValue != null) {
      if (targetValue! > maxVal) maxVal = targetValue!;
      if (targetValue! < minVal) minVal = targetValue!;
    }

    if (targetTrendData != null && targetTrendData!.isNotEmpty) {
      for (final val in targetTrendData!) {
        if (val > maxVal) maxVal = val;
        if (val < minVal) minVal = val;
      }
    }

    final range = maxVal - minVal;

    // Avoid division by zero if all values are equal
    final adjustedRange = range == 0 ? 1 : range;

    final stepX = dataPoints.length > 1
        ? size.width / (dataPoints.length - 1)
        : 0.0;

    for (var i = 0; i < dataPoints.length; i++) {
      final x = i * stepX;
      // Invert Y axis so higher values are at the top
      final y =
          size.height -
          ((dataPoints[i] - minVal) / adjustedRange) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, y);
      } else {
        // Simple cubic bezier curve for smoothing (could be improved)
        final prevX = (i - 1) * stepX;
        final prevY =
            size.height -
            ((dataPoints[i - 1] - minVal) / adjustedRange) * size.height;

        final controlX1 = prevX + (x - prevX) / 2;
        final controlY1 = prevY;
        final controlX2 = prevX + (x - prevX) / 2;
        final controlY2 = y;

        path.cubicTo(controlX1, controlY1, controlX2, controlY2, x, y);
        fillPath.cubicTo(controlX1, controlY1, controlX2, controlY2, x, y);
      }
    }

    // Line style
    final paintLine = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (dashed) {
      _drawDashedPath(canvas, path, paintLine);
    } else {
      canvas.drawPath(path, paintLine);
    }

    // Gradient fill style
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    final paintFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          gradientColor.withValues(alpha: 0.4),
          gradientColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    // Draw Target Trend Area (Background)
    if (targetTrendData != null && targetTrendData!.isNotEmpty) {
      final paintTargetArea = Paint()
        ..color =
            targetLineColor?.withValues(alpha: 0.15) ??
            Colors.white.withValues(alpha: 0.1)
        ..style = PaintingStyle.fill;

      final targetStepX = targetTrendData!.length > 1
          ? size.width / (targetTrendData!.length - 1)
          : 0.0;

      final targetPath = Path();
      for (var i = 0; i < targetTrendData!.length; i++) {
        final x = i * targetStepX;
        var y =
            size.height -
            ((targetTrendData![i] - minVal) / adjustedRange) * size.height;

        // Ensure y is within bounds
        if (y < 0) y = 0;
        if (y > size.height) y = size.height;

        if (i == 0) {
          targetPath.moveTo(x, y);
        } else {
          final prevX = (i - 1) * targetStepX;
          var prevY =
              size.height -
              ((targetTrendData![i - 1] - minVal) / adjustedRange) *
                  size.height;
          if (prevY < 0) prevY = 0;
          if (prevY > size.height) prevY = size.height;

          // Simple curve to match the main line
          final controlX1 = prevX + (x - prevX) / 2;
          final controlY1 = prevY;
          final controlX2 = prevX + (x - prevX) / 2;
          final controlY2 = y;

          targetPath.cubicTo(controlX1, controlY1, controlX2, controlY2, x, y);
        }
      }

      // Close the path down to the bottom
      targetPath.lineTo(size.width, size.height);
      targetPath.lineTo(0, size.height);
      targetPath.close();

      canvas.drawPath(targetPath, paintTargetArea);
    }

    if (!dashed) {
      canvas.drawPath(fillPath, paintFill);
    }

    // Draw Target Line (flat)
    if (targetValue != null) {
      final y =
          size.height - ((targetValue! - minVal) / adjustedRange) * size.height;
      if (y >= 0 && y <= size.height) {
        final paintTarget = Paint()
          ..color = targetLineColor ?? Colors.white.withValues(alpha: 0.5)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;

        const dashWidth = 5.0;
        const dashSpace = 5.0;
        var currentX = 0.0;
        while (currentX < size.width) {
          canvas.drawLine(
            Offset(currentX, y),
            Offset(currentX + dashWidth, y),
            paintTarget,
          );
          currentX += dashWidth + dashSpace;
        }
      }
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const dashLength = 6.0;
    const gapLength = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant MiniTrendPainter oldDelegate) {
    return oldDelegate.dataPoints != dataPoints ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.targetValue != targetValue ||
        oldDelegate.targetTrendData != targetTrendData ||
        oldDelegate.gradientColor != gradientColor ||
        oldDelegate.dashed != dashed;
  }
}
