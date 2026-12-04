import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:orion_ui_example/examples/stays/state/stays_models.dart';

/// Rounded artwork frame painting offline minimalist architectural scenes with
/// a crisp foreground `1px` inset hairline (`DecoratedBox.foreground`, never a
/// bordered `Container` around `ClipRRect`).
class StayArtworkFrame extends StatelessWidget {
  const StayArtworkFrame({
    super.key,
    required this.scene,
    this.borderRadius = BorderRadius.zero,
    this.variant = 0,
    this.showOutline = true,
    this.outlineColor,
    this.outlineWidth = 1.0,
  });

  final StayArtworkScene scene;
  final BorderRadius borderRadius;
  final int variant;
  final bool showOutline;
  final Color? outlineColor;
  final double outlineWidth;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color effectiveOutline =
        outlineColor ??
        (isDark ? const Color(0x1AFFFFFF) : const Color(0x1A000000));

    final Widget clipped = ClipRRect(
      borderRadius: borderRadius,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _StayScenePainter(scene: scene, variant: variant % 4),
          child: const SizedBox.expand(),
        ),
      ),
    );

    if (!showOutline) return clipped;

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: Border.all(color: effectiveOutline, width: outlineWidth),
      ),
      child: clipped,
    );
  }
}

class _StayScenePainter extends CustomPainter {
  const _StayScenePainter({required this.scene, required this.variant});

  final StayArtworkScene scene;
  final int variant;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    switch (scene) {
      case StayArtworkScene.cliffsideVilla:
        _paintCliffsideVilla(canvas, size);
      case StayArtworkScene.kyotoMachiya:
        _paintKyotoMachiya(canvas, size);
      case StayArtworkScene.nordicAFrame:
        _paintNordicAFrame(canvas, size);
      case StayArtworkScene.amalfiTerrace:
        _paintAmalfiTerrace(canvas, size);
      case StayArtworkScene.canalLoft:
        _paintCanalLoft(canvas, size);
      case StayArtworkScene.forestGlass:
        _paintForestGlass(canvas, size);
    }
    if (variant > 0) {
      const List<Color> tints = <Color>[
        Colors.transparent,
        Color(0x1CFFE4B5),
        Color(0x221E3A5F),
        Color(0x18F59E0B),
      ];
      canvas.drawRect(Offset.zero & size, Paint()..color = tints[variant]);
    }
  }

  void _grad(Canvas c, Rect r, List<Color> colors) {
    c.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(r),
    );
  }

  void _box(Canvas c, double x, double y, double w, double h, int hex) =>
      c.drawRect(Rect.fromLTWH(x, y, w, h), Paint()..color = Color(hex));

  void _paintCliffsideVilla(Canvas c, Size s) {
    final double w = s.width;
    final double h = s.height;
    _grad(c, Offset.zero & s, const <Color>[
      Color(0xFF476B8C),
      Color(0xFFE0986E),
      Color(0xFFF6C692),
    ]);
    final double sunX = w * (0.26 + variant * 0.06);
    c.drawCircle(
      Offset(sunX, h * 0.34),
      math.min(w, h) * 0.13,
      Paint()..color = const Color(0xFFFFEBD2),
    );
    _grad(c, Rect.fromLTWH(0, h * 0.50, w, h * 0.50), const <Color>[
      Color(0xFF335B73),
      Color(0xFF1F3C4F),
    ]);
    final Paint shimmer = Paint()..color = const Color(0x66FFD8A8);
    for (int i = 0; i < 4; i++) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(sunX, h * (0.55 + i * 0.055)),
            width: w * (0.20 - i * 0.03),
            height: 2.2,
          ),
          const Radius.circular(2),
        ),
        shimmer,
      );
    }
    final Path cliff = Path()
      ..moveTo(w * 0.34, h)
      ..lineTo(w * 0.44, h * 0.68)
      ..lineTo(w, h * 0.66)
      ..lineTo(w, h)
      ..close();
    c.drawPath(cliff, Paint()..color = const Color(0xFF2B2A29));
    _box(c, w * 0.42, h * 0.48, w * 0.54, h * 0.045, 0xFF4B3728);
    _box(c, w * 0.47, h * 0.525, w * 0.46, h * 0.155, 0xFF20252A);
    _box(c, w * 0.50, h * 0.545, w * 0.19, h * 0.12, 0xFFEFC68B);
    _box(c, w * 0.72, h * 0.545, w * 0.18, h * 0.12, 0xFFDDA869);
    _box(c, w * 0.36, h * 0.68, w * 0.60, h * 0.055, 0xFF69A8B8);
    _box(c, w * 0.36, h * 0.735, w * 0.60, h * 0.025, 0xFFE5DFD5);
  }

  void _paintKyotoMachiya(Canvas c, Size s) {
    final double w = s.width;
    final double h = s.height;
    _grad(c, Offset.zero & s, const <Color>[
      Color(0xFFB5C7BE),
      Color(0xFFDDE3DC),
      Color(0xFFEAECE6),
    ]);
    final Path hills = Path()
      ..moveTo(0, h * 0.54)
      ..quadraticBezierTo(w * 0.28, h * 0.34, w * 0.56, h * 0.46)
      ..quadraticBezierTo(w * 0.80, h * 0.55, w, h * 0.42)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    c.drawPath(hills, Paint()..color = const Color(0xFF8CA093));
    _box(c, 0, h * 0.68, w, h * 0.32, 0xFF4B624E);
    final Paint stone = Paint()..color = const Color(0xFFD5D2C9);
    for (int i = 0; i < 3; i++) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(w * (0.42 + i * 0.08), h * (0.76 + i * 0.075)),
          width: w * (0.14 + i * 0.03),
          height: h * 0.042,
        ),
        stone,
      );
    }
    final Path roof = Path()
      ..moveTo(w * 0.14, h * 0.50)
      ..lineTo(w * 0.50, h * 0.36)
      ..lineTo(w * 0.86, h * 0.50)
      ..close();
    c.drawPath(roof, Paint()..color = const Color(0xFF2D2A27));
    _box(c, w * 0.20, h * 0.50, w * 0.60, h * 0.22, 0xFF43372F);
    _box(c, w * 0.28, h * 0.54, w * 0.44, h * 0.15, 0xFFF3D7A2);
    final Paint lattice = Paint()
      ..color = const Color(0xFF534033)
      ..strokeWidth = 1.6;
    for (int i = 1; i <= 3; i++) {
      final double x = w * (0.28 + i * 0.11);
      c.drawLine(Offset(x, h * 0.54), Offset(x, h * 0.69), lattice);
    }
    c.drawLine(
      Offset(w * 0.28, h * 0.615),
      Offset(w * 0.72, h * 0.615),
      lattice,
    );
    c.drawCircle(
      Offset(w * 0.14, h * 0.28),
      math.min(w, h) * 0.14,
      Paint()..color = const Color(0xFFB34A3C),
    );
    c.drawCircle(
      Offset(w * 0.25, h * 0.22),
      math.min(w, h) * 0.09,
      Paint()..color = const Color(0xFFC85B48),
    );
  }

  void _paintNordicAFrame(Canvas c, Size s) {
    final double w = s.width;
    final double h = s.height;
    _grad(c, Offset.zero & s, const <Color>[
      Color(0xFF0C1A2A),
      Color(0xFF153447),
      Color(0xFF1F4E5B),
    ]);
    final Path aurora = Path()
      ..moveTo(0, h * 0.28)
      ..quadraticBezierTo(w * 0.35, h * 0.12, w * 0.65, h * 0.25)
      ..quadraticBezierTo(w * 0.85, h * 0.32, w, h * 0.16)
      ..lineTo(w, h * 0.30)
      ..quadraticBezierTo(w * 0.72, h * 0.42, w * 0.38, h * 0.28)
      ..quadraticBezierTo(w * 0.16, h * 0.34, 0, h * 0.38)
      ..close();
    c.drawPath(aurora, Paint()..color = const Color(0x525EEAD4));
    final Path peak = Path()
      ..moveTo(0, h * 0.64)
      ..lineTo(w * 0.26, h * 0.40)
      ..lineTo(w * 0.54, h * 0.58)
      ..lineTo(w * 0.82, h * 0.36)
      ..lineTo(w, h * 0.54)
      ..lineTo(w, h * 0.72)
      ..lineTo(0, h * 0.72)
      ..close();
    c.drawPath(peak, Paint()..color = const Color(0xFF284354));
    _box(c, 0, h * 0.68, w, h * 0.12, 0xFFDCE6EC);
    _grad(c, Rect.fromLTWH(0, h * 0.78, w, h * 0.22), const <Color>[
      Color(0xFF112636),
      Color(0xFF0B1823),
    ]);
    final Path cabin = Path()
      ..moveTo(w * 0.50, h * 0.34)
      ..lineTo(w * 0.76, h * 0.74)
      ..lineTo(w * 0.24, h * 0.74)
      ..close();
    c.drawPath(cabin, Paint()..color = const Color(0xFF252324));
    final Path glass = Path()
      ..moveTo(w * 0.50, h * 0.42)
      ..lineTo(w * 0.68, h * 0.72)
      ..lineTo(w * 0.32, h * 0.72)
      ..close();
    c.drawPath(glass, Paint()..color = const Color(0xFFF6C473));
    final Paint mullion = Paint()
      ..color = const Color(0xFF252324)
      ..strokeWidth = 2.0;
    c.drawLine(Offset(w * 0.50, h * 0.42), Offset(w * 0.50, h * 0.72), mullion);
    c.drawLine(Offset(w * 0.38, h * 0.58), Offset(w * 0.62, h * 0.58), mullion);
    c.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.87),
        width: w * 0.26,
        height: h * 0.08,
      ),
      Paint()..color = const Color(0x4DF6C473),
    );
  }

  void _paintAmalfiTerrace(Canvas c, Size s) {
    final double w = s.width;
    final double h = s.height;
    _grad(c, Offset.zero & s, const <Color>[
      Color(0xFF5FA6D9),
      Color(0xFF9ACCEB),
      Color(0xFFDDEEF7),
    ]);
    _grad(c, Rect.fromLTWH(0, h * 0.48, w, h * 0.52), const <Color>[
      Color(0xFF2B7AB0),
      Color(0xFF1F5D8C),
    ]);
    final Path cape = Path()
      ..moveTo(0, h * 0.50)
      ..quadraticBezierTo(w * 0.26, h * 0.38, w * 0.50, h * 0.50)
      ..close();
    c.drawPath(cape, Paint()..color = const Color(0xFF7B95A8));
    _box(c, w * 0.46, h * 0.28, w * 0.54, h * 0.72, 0xFFF3EFE6);
    c.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.56, h * 0.38, w * 0.30, h * 0.36),
        topLeft: Radius.circular(w * 0.15),
        topRight: Radius.circular(w * 0.15),
      ),
      Paint()..color = const Color(0xFF3A87BD),
    );
    _box(c, 0, h * 0.74, w, h * 0.26, 0xFFD59B76);
    _box(c, 0, h * 0.72, w, h * 0.03, 0xFFEFECE4);
    c.drawCircle(
      Offset(w * 0.12, h * 0.18),
      math.min(w, h) * 0.14,
      Paint()..color = const Color(0xFF426E47),
    );
    final Paint lemon = Paint()..color = const Color(0xFFF6D55C);
    c.drawCircle(Offset(w * 0.10, h * 0.22), 5.0, lemon);
    c.drawCircle(Offset(w * 0.20, h * 0.14), 4.5, lemon);
  }

  void _paintCanalLoft(Canvas c, Size s) {
    final double w = s.width;
    final double h = s.height;
    _grad(c, Offset.zero & s, const <Color>[
      Color(0xFFC8D8E6),
      Color(0xFFE7DFD6),
      Color(0xFFF3E7D8),
    ]);
    _box(c, w * 0.06, h * 0.34, w * 0.30, h * 0.42, 0xFF7B483A);
    _box(c, w * 0.36, h * 0.26, w * 0.32, h * 0.50, 0xFF2F3E46);
    _box(c, w * 0.68, h * 0.32, w * 0.26, h * 0.44, 0xFFB7997B);
    _box(c, w * 0.44, h * 0.19, w * 0.16, h * 0.07, 0xFF2F3E46);
    for (int col = 0; col < 2; col++) {
      for (int row = 0; row < 2; row++) {
        _box(
          c,
          w * (0.41 + col * 0.12),
          h * (0.34 + row * 0.18),
          w * 0.09,
          h * 0.13,
          0xFFFBE6BE,
        );
      }
    }
    _box(c, 0, h * 0.72, w, h * 0.05, 0xFF5A5B5C);
    _grad(c, Rect.fromLTWH(0, h * 0.77, w, h * 0.23), const <Color>[
      Color(0xFF47626E),
      Color(0xFF314954),
    ]);
    _box(c, w * 0.41, h * 0.82, w * 0.21, h * 0.06, 0x45FBE6BE);
  }

  void _paintForestGlass(Canvas c, Size s) {
    final double w = s.width;
    final double h = s.height;
    _grad(c, Offset.zero & s, const <Color>[
      Color(0xFFC2D4C8),
      Color(0xFF8AA896),
      Color(0xFF3E614E),
    ]);
    final Path ridge = Path()
      ..moveTo(0, h * 0.48)
      ..quadraticBezierTo(w * 0.30, h * 0.30, w * 0.60, h * 0.44)
      ..quadraticBezierTo(w * 0.84, h * 0.32, w, h * 0.46)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    c.drawPath(ridge, Paint()..color = const Color(0xFF2D4B3B));
    _box(c, 0, h * 0.72, w, h * 0.28, 0xFF1F362B);
    _box(c, w * 0.16, h * 0.44, w * 0.68, h * 0.04, 0xFF1A1E1C);
    _box(c, w * 0.20, h * 0.48, w * 0.60, h * 0.22, 0xFF212624);
    _box(c, w * 0.23, h * 0.50, w * 0.25, h * 0.18, 0xFFF0CB8D);
    _box(c, w * 0.51, h * 0.50, w * 0.26, h * 0.18, 0xFFE0B472);
    _box(c, w * 0.14, h * 0.70, w * 0.72, h * 0.045, 0xFF6B4C35);
  }

  @override
  bool shouldRepaint(_StayScenePainter oldDelegate) =>
      oldDelegate.scene != scene || oldDelegate.variant != variant;
}
