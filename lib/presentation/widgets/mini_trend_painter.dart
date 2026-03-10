import 'package:flutter/material.dart';

class MiniTrendPainter extends CustomPainter {
  final List<double> dataPoints;
  final Color lineColor;
  final Color gradientColor;
  final double? targetValue;
  final Color? targetLineColor;

  MiniTrendPainter({
    required this.dataPoints,
    required this.lineColor,
    required this.gradientColor,
    this.targetValue,
    this.targetLineColor,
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

    // Draw Target Line
    if (targetValue != null) {
      final y =
          size.height - ((targetValue! - minVal) / adjustedRange) * size.height;
      if (y >= 0 && y <= size.height) {
        final paintTarget = Paint()
          ..color = targetLineColor ?? Colors.white.withValues(alpha: 0.5)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;

        // Draw dashed line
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

  @override
  bool shouldRepaint(covariant MiniTrendPainter oldDelegate) {
    return oldDelegate.dataPoints != dataPoints ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.targetValue != targetValue ||
        oldDelegate.gradientColor != gradientColor;
  }
}
