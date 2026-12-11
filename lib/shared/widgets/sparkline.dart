import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Line chart of a list of values. Pure drawing, no market knowledge.
///
/// With [showAxis] it also draws faint gridlines with price labels and a dot
/// on the latest value, which suits the larger charts.
class SparkLine extends StatelessWidget {
  const SparkLine({
    super.key,
    required this.points,
    required this.color,
    this.width = double.infinity,
    this.height = 28,
    this.fill = false,
    this.showAxis = false,
  });

  final List<double> points;
  final Color color;
  final double width;
  final double height;
  final bool fill;
  final bool showAxis;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size(width, height),
        painter: _SparkPainter(
          points: points,
          color: color,
          fill: fill,
          showAxis: showAxis,
        ),
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter({
    required this.points,
    required this.color,
    required this.fill,
    required this.showAxis,
  });

  final List<double> points;
  final Color color;
  final bool fill;
  final bool showAxis;

  static const double _axisWidth = 62;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2 || size.isEmpty) return;

    final inset = showAxis ? 8.0 : 2.0;
    final plotWidth = size.width - (showAxis ? _axisWidth : 0);
    final plotHeight = size.height - inset * 2;
    if (plotWidth <= 0 || plotHeight <= 0) return;

    final dataLow = points.reduce(math.min);
    final dataHigh = points.reduce(math.max);
    final padding = showAxis ? (dataHigh - dataLow) * 0.08 : 0.0;
    final low = dataLow - padding;
    var high = dataHigh + padding;
    if (high - low <= 0) high = low + 1;

    double yOf(double value) =>
        inset + plotHeight - (value - low) / (high - low) * plotHeight;

    if (showAxis) _paintGrid(canvas, plotWidth, low, high, yOf);

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = plotWidth * i / (points.length - 1);
      final y = yOf(points[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    if (fill) {
      final area = Path.from(path)
        ..lineTo(plotWidth, size.height - inset)
        ..lineTo(0, size.height - inset)
        ..close();
      canvas.drawPath(area, Paint()..color = color.withValues(alpha: 0.08));
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = fill ? 1.8 : 1.4
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    if (showAxis) {
      canvas.drawCircle(
        Offset(plotWidth, yOf(points.last)),
        3.5,
        Paint()..color = color,
      );
    }
  }

  void _paintGrid(
    Canvas canvas,
    double plotWidth,
    double low,
    double high,
    double Function(double) yOf,
  ) {
    final line = Paint()
      ..color = AppColors.border.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final value = high - (high - low) * i / 2;
      final y = yOf(value);
      canvas.drawLine(Offset(0, y), Offset(plotWidth, y), line);
      final label = TextPainter(
        text: TextSpan(
          text: value.toStringAsFixed(2),
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(plotWidth + 8, y - label.height / 2));
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.points != points ||
      old.color != color ||
      old.fill != fill ||
      old.showAxis != showAxis;
}
