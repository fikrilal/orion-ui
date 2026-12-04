import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Crisp, zero-asset circular geometric currency flag painted via [CustomPainter]
/// with a subtle `1px` inside foreground ring that adapts to Light and Dark.
class CurrencyFlag extends StatelessWidget {
  const CurrencyFlag({super.key, required this.code, this.size = 28.0});

  final String code;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: '$code flag',
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _CurrencyFlagPainter(
            code: code.toUpperCase(),
            ringColor: isDark
                ? const Color(0x1AFFFFFF)
                : const Color(0x1A000000),
          ),
        ),
      ),
    );
  }
}

class _CurrencyFlagPainter extends CustomPainter {
  const _CurrencyFlagPainter({required this.code, required this.ringColor});

  final String code;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Rect bounds = Offset.zero & size;
    final Offset center = Offset(w / 2, h / 2);
    final double radius = math.min(w, h) / 2;

    canvas.save();
    canvas.clipPath(Path()..addOval(bounds));

    switch (code) {
      case 'USD':
        _paintUsd(canvas, size);
      case 'EUR':
        _paintEur(canvas, size);
      case 'GBP':
        _paintGbp(canvas, size);
      case 'SGD':
        _paintSgd(canvas, size);
      case 'IDR':
        _paintIdr(canvas, size);
      case 'JPY':
        _paintJpy(canvas, size);
      case 'AUD':
        _paintAud(canvas, size);
      default:
        canvas.drawRect(bounds, Paint()..color = const Color(0xFF475569));
    }

    canvas.restore();

    // Paint subtle 1px inside ring on top of clipped flag art.
    final Paint ring = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, math.max(0.0, radius - 0.5), ring);
  }

  void _paintUsd(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    final Paint red = Paint()..color = const Color(0xFFB91C1C);
    const int stripes = 11;
    final double stripeH = h / stripes;
    for (int i = 0; i < stripes; i += 2) {
      canvas.drawRect(Rect.fromLTWH(0, i * stripeH, w, stripeH), red);
    }

    final Rect canton = Rect.fromLTWH(0, 0, w * 0.52, h * 0.54);
    canvas.drawRect(canton, Paint()..color = const Color(0xFF1E3A8A));

    final Paint star = Paint()..color = Colors.white;
    final double dotR = math.max(0.65, w * 0.028);
    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        final double dx = canton.left + canton.width * (0.26 + col * 0.25);
        final double dy = canton.top + canton.height * (0.28 + row * 0.24);
        canvas.drawCircle(Offset(dx, dy), dotR, star);
      }
    }
  }

  void _paintEur(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF1D4ED8),
    );
    final Paint gold = Paint()..color = const Color(0xFFFACC15);
    final Offset center = Offset(w / 2, h / 2);
    final double ringR = w * 0.30;
    final double starR = math.max(0.85, w * 0.042);
    for (int i = 0; i < 12; i++) {
      final double angle = (i * math.pi * 2 / 12) - math.pi / 2;
      final Offset p = Offset(
        center.dx + ringR * math.cos(angle),
        center.dy + ringR * math.sin(angle),
      );
      canvas.drawCircle(p, starR, gold);
    }
  }

  void _paintGbp(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF1E3A8A),
    );

    final Paint whiteDiag = Paint()
      ..color = Colors.white
      ..strokeWidth = w * 0.18
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset.zero, Offset(w, h), whiteDiag);
    canvas.drawLine(Offset(w, 0), Offset(0, h), whiteDiag);

    final Paint redDiag = Paint()
      ..color = const Color(0xFFDC2626)
      ..strokeWidth = w * 0.075
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset.zero, Offset(w, h), redDiag);
    canvas.drawLine(Offset(w, 0), Offset(0, h), redDiag);

    final Paint whiteCross = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(w * 0.36, 0, w * 0.28, h), whiteCross);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.36, w, h * 0.28), whiteCross);

    final Paint redCross = Paint()..color = const Color(0xFFDC2626);
    canvas.drawRect(Rect.fromLTWH(w * 0.42, 0, w * 0.16, h), redCross);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.42, w, h * 0.16), redCross);
  }

  void _paintSgd(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.5),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.5, w, h * 0.5),
      Paint()..color = Colors.white,
    );

    // White crescent in upper left
    canvas.drawCircle(
      Offset(w * 0.34, h * 0.29),
      w * 0.145,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.40, h * 0.29),
      w * 0.125,
      Paint()..color = const Color(0xFFDC2626),
    );

    // 5 small stars in pentagon to right of crescent
    final Paint star = Paint()..color = Colors.white;
    final Offset sCenter = Offset(w * 0.50, h * 0.29);
    final double orbit = w * 0.078;
    final double dotR = math.max(0.7, w * 0.026);
    for (int i = 0; i < 5; i++) {
      final double a = (i * math.pi * 2 / 5) - math.pi / 2;
      canvas.drawCircle(
        Offset(
          sCenter.dx + orbit * math.cos(a),
          sCenter.dy + orbit * math.sin(a),
        ),
        dotR,
        star,
      );
    }
  }

  void _paintIdr(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.5),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.5, w, h * 0.5),
      Paint()..color = Colors.white,
    );
  }

  void _paintJpy(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    canvas.drawCircle(
      Offset(w / 2, h / 2),
      w * 0.27,
      Paint()..color = const Color(0xFFBC002D),
    );
  }

  void _paintAud(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF1E3A8A),
    );

    // Mini Union Jack canton
    final double cw = w * 0.52;
    final double ch = h * 0.48;
    final Paint whiteCross = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(cw * 0.36, 0, cw * 0.28, ch), whiteCross);
    canvas.drawRect(Rect.fromLTWH(0, ch * 0.36, cw, ch * 0.28), whiteCross);
    final Paint redCross = Paint()..color = const Color(0xFFDC2626);
    canvas.drawRect(Rect.fromLTWH(cw * 0.42, 0, cw * 0.16, ch), redCross);
    canvas.drawRect(Rect.fromLTWH(0, ch * 0.42, cw, ch * 0.16), redCross);

    // Commonwealth star & Southern Cross
    final Paint star = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.28, h * 0.72), w * 0.068, star);
    final List<Offset> cross = <Offset>[
      Offset(w * 0.74, h * 0.24),
      Offset(w * 0.66, h * 0.48),
      Offset(w * 0.83, h * 0.45),
      Offset(w * 0.75, h * 0.74),
      Offset(w * 0.79, h * 0.59),
    ];
    for (int i = 0; i < cross.length; i++) {
      canvas.drawCircle(cross[i], i == 4 ? w * 0.024 : w * 0.036, star);
    }
  }

  @override
  bool shouldRepaint(_CurrencyFlagPainter oldDelegate) =>
      code != oldDelegate.code || ringColor != oldDelegate.ringColor;
}
