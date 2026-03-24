import 'package:flutter/material.dart';
import 'dart:math' as math;

class MiniTrendPainter extends CustomPainter {
  final List<double> dataPoints;
  final Color lineColor;
  final Color gradientColor;
  final double? targetValue;
  final Color? targetLineColor;
  final List<double>? targetTrendData;

  MiniTrendPainter({
    required this.dataPoints,
    required this.lineColor,
    required this.gradientColor,
    this.targetValue,
    this.targetLineColor,
    this.targetTrendData,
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

    // Vermeide Division durch Null, wenn alle Werte gleich sind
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

    canvas.drawPath(fillPath, paintFill);
    canvas.drawPath(path, paintLine);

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

    // Draw Target Trend Line (dynamic dashed line)
    if (targetTrendData != null && targetTrendData!.isNotEmpty) {
      final paintTarget = Paint()
        ..color = targetLineColor ?? Colors.white.withValues(alpha: 0.5)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;

      final targetStepX = targetTrendData!.length > 1
          ? size.width / (targetTrendData!.length - 1)
          : 0.0;

      void drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
        const int dashWidth = 5;
        const int dashSpace = 5;
        double dx = p2.dx - p1.dx;
        double dy = p2.dy - p1.dy;
        double distance = math.sqrt(dx * dx + dy * dy);

        // Vermeide Division durch Null
        if (distance == 0) return;

        int dashes = (distance / (dashWidth + dashSpace)).floor();

        for (int i = 0; i < dashes; i++) {
          double startX =
              p1.dx + (dx / distance) * (i * (dashWidth + dashSpace));
          double startY =
              p1.dy + (dy / distance) * (i * (dashWidth + dashSpace));
          double endX = startX + (dx / distance) * dashWidth;
          double endY = startY + (dy / distance) * dashWidth;
          canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
        }
      }

      Offset? previousPoint;
      for (var i = 0; i < targetTrendData!.length; i++) {
        final x = i * targetStepX;
        var y =
            size.height -
            ((targetTrendData![i] - minVal) / adjustedRange) * size.height;

        final currentPoint = Offset(x, y);

        if (previousPoint != null) {
          drawDashedLine(canvas, previousPoint, currentPoint, paintTarget);
        }
        previousPoint = currentPoint;
      }
    }
  }

  @override
  bool shouldRepaint(covariant MiniTrendPainter oldDelegate) {
    return oldDelegate.dataPoints != dataPoints ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.targetValue != targetValue ||
        oldDelegate.targetTrendData != targetTrendData ||
        oldDelegate.gradientColor != gradientColor;
  }
}
