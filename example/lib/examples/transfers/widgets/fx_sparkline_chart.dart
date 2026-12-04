import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/transfers/state/transfers_models.dart';

/// Minimal Wise-style 30-day FX line chart with horizontal dashed hairline
/// guides, smooth rate curve in `scheme.primary`, glowing live end dot,
/// right-aligned tabular Y-axis ticks, and bottom time markers.
class FxSparklineChart extends StatelessWidget {
  const FxSparklineChart({
    super.key,
    required this.points,
    required this.rateDecimals,
    this.startLabel = '30d ago',
    this.endLabel = 'Today',
    this.isLoading = false,
  });

  final List<double> points;
  final int rateDecimals;
  final String startLabel;
  final String endLabel;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    if (isLoading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OrionSkeleton(
            height: 112.0,
            borderRadius: BorderRadius.circular(OrionRadii.radius12),
          ),
          const SizedBox(height: OrionSpacing.space8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              OrionSkeleton(width: 52.0, height: 12.0),
              OrionSkeleton(width: 44.0, height: 12.0),
            ],
          ),
        ],
      );
    }

    final double minRaw = points.isEmpty ? 0.0 : points.reduce(math.min);
    final double maxRaw = points.isEmpty ? 1.0 : points.reduce(math.max);
    final double span = math.max(maxRaw - minRaw, maxRaw.abs() * 0.008);
    final double pad = span * 0.18;
    final double minY = minRaw - pad;
    final double maxY = maxRaw + pad;
    final double midY = (minY + maxY) / 2.0;

    final TextStyle tickStyle = TextStyle(
      fontSize: 11.0,
      height: 1.2,
      fontWeight: FontWeight.w500,
      color: scheme.onSurfaceVariant,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );

    final TextStyle axisStyle = TextStyle(
      fontSize: 12.0,
      height: 1.2,
      fontWeight: FontWeight.w500,
      color: scheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 112.0,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: CustomPaint(
                  painter: _FxSparklinePainter(
                    points: points,
                    minY: minY,
                    maxY: maxY,
                    lineColor: scheme.primary,
                    gridColor: scheme.outlineVariant,
                    cutoutColor: isDark
                        ? scheme.surfaceContainer
                        : scheme.surface,
                    isDark: isDark,
                  ),
                ),
              ),
              const SizedBox(width: OrionSpacing.space12),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    formatGroupedNumber(maxY, decimals: rateDecimals),
                    style: tickStyle,
                  ),
                  Text(
                    formatGroupedNumber(midY, decimals: rateDecimals),
                    style: tickStyle,
                  ),
                  Text(
                    formatGroupedNumber(minY, decimals: rateDecimals),
                    style: tickStyle,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: OrionSpacing.space8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(startLabel, style: axisStyle),
            Text(endLabel, style: axisStyle),
          ],
        ),
      ],
    );
  }
}

class _FxSparklinePainter extends CustomPainter {
  const _FxSparklinePainter({
    required this.points,
    required this.minY,
    required this.maxY,
    required this.lineColor,
    required this.gridColor,
    required this.cutoutColor,
    required this.isDark,
  });

  final List<double> points;
  final double minY;
  final double maxY;
  final Color lineColor;
  final Color gridColor;
  final Color cutoutColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    const double topPad = 8.0;
    const double bottomPad = 8.0;
    const double rightPad = 10.0;
    final double plotWidth = math.max(1.0, size.width - rightPad);
    final double plotHeight = math.max(1.0, size.height - topPad - bottomPad);

    // Horizontal dashed hairline grid lines + right axis hair.
    final Paint gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (final double frac in const <double>[0.0, 0.5, 1.0]) {
      final double y = topPad + plotHeight * frac;
      _drawDashedHorizontalLine(canvas, 0.0, size.width, y, gridPaint);
    }
    canvas.drawLine(
      Offset(size.width - 0.5, topPad),
      Offset(size.width - 0.5, topPad + plotHeight),
      gridPaint,
    );

    if (points.length < 2) return;

    final double range = math.max(1e-9, maxY - minY);
    final List<Offset> coords = List<Offset>.generate(points.length, (int i) {
      final double t = i / (points.length - 1);
      final double x = t * plotWidth;
      final double norm = ((points[i] - minY) / range).clamp(0.0, 1.0);
      final double y = topPad + plotHeight * (1.0 - norm);
      return Offset(x, y);
    }, growable: false);

    final Path curvePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (int i = 0; i < coords.length - 1; i++) {
      final Offset current = coords[i];
      final Offset next = coords[i + 1];
      final Offset mid = Offset(
        (current.dx + next.dx) / 2.0,
        (current.dy + next.dy) / 2.0,
      );
      if (i == 0) {
        curvePath.lineTo(mid.dx, mid.dy);
      } else {
        curvePath.quadraticBezierTo(current.dx, current.dy, mid.dx, mid.dy);
      }
    }
    curvePath.lineTo(coords.last.dx, coords.last.dy);

    // Soft ambient area tint beneath curve.
    final Path areaPath = Path.from(curvePath)
      ..lineTo(coords.last.dx, topPad + plotHeight)
      ..lineTo(coords.first.dx, topPad + plotHeight)
      ..close();
    final Paint areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          lineColor.withValues(alpha: isDark ? 0.14 : 0.09),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, topPad, plotWidth, plotHeight));
    canvas.drawPath(areaPath, areaPaint);

    // Smooth primary curve stroke.
    final Paint linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.25
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(curvePath, linePaint);

    // Glowing live endpoint dot.
    final Offset last = coords.last;
    canvas.drawCircle(
      last,
      10.0,
      Paint()..color = lineColor.withValues(alpha: isDark ? 0.24 : 0.16),
    );
    canvas.drawCircle(last, 5.5, Paint()..color = cutoutColor);
    canvas.drawCircle(last, 4.0, Paint()..color = lineColor);
  }

  void _drawDashedHorizontalLine(
    Canvas canvas,
    double startX,
    double endX,
    double y,
    Paint paint,
  ) {
    const double dash = 3.0;
    const double gap = 3.0;
    double x = startX;
    while (x < endX) {
      final double x2 = math.min(x + dash, endX);
      canvas.drawLine(Offset(x, y), Offset(x2, y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_FxSparklinePainter oldDelegate) =>
      points != oldDelegate.points ||
      minY != oldDelegate.minY ||
      maxY != oldDelegate.maxY ||
      lineColor != oldDelegate.lineColor ||
      gridColor != oldDelegate.gridColor ||
      cutoutColor != oldDelegate.cutoutColor ||
      isDark != oldDelegate.isDark;
}
