import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

/// Theme-adaptive virtual multi-currency card rendered strictly from ambient
/// `ColorScheme` tokens (`primary`/`onPrimary` in Light and
/// `primaryContainer`/`onPrimaryContainer` in Dark) for WCAG AA contrast across
/// all 6 Orion brand accents.
class VirtualDebitCard extends StatelessWidget {
  const VirtualDebitCard({
    super.key,
    required this.frozen,
    required this.showDetails,
  });

  final bool frozen;
  final bool showDetails;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg = frozen
        ? scheme.surfaceContainerHigh
        : (isDark ? scheme.primaryContainer : scheme.primary);
    final Color fg = frozen
        ? scheme.onSurface
        : (isDark ? scheme.onPrimaryContainer : scheme.onPrimary);
    final BorderRadius radius = BorderRadius.circular(20.0);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: isDark || frozen
            ? null
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x18000000),
                  blurRadius: 24.0,
                  offset: Offset(0.0, 10.0),
                ),
              ],
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: frozen
            ? BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: scheme.outlineVariant),
              )
            : const BoxDecoration(),
        child: ClipRRect(
          borderRadius: radius,
          child: ColoredBox(
            color: bg,
            child: CustomPaint(
              painter: _CardPatternPainter(accent: fg.withValues(alpha: 0.08)),
              child: Padding(
                padding: const EdgeInsets.all(OrionSpacing.space24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            'Orion Multi-Currency',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.1,
                              color: fg,
                            ),
                          ),
                        ),
                        const SizedBox(width: OrionSpacing.space8),
                        if (frozen)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                              vertical: 3.0,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(
                                OrionRadii.radiusPill,
                              ),
                            ),
                            child: Text(
                              'Frozen',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: scheme.onPrimary,
                              ),
                            ),
                          )
                        else
                          Icon(
                            Icons.contactless_rounded,
                            size: 22.0,
                            color: fg,
                          ),
                      ],
                    ),
                    const SizedBox(height: 36.0),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        showDetails
                            ? '4532  8910  7741  4829'
                            : '••••  ••••  ••••  4829',
                        style: TextStyle(
                          fontSize: 20.0,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                          color: fg,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        _CardMetaColumn(
                          label: 'CARDHOLDER',
                          value: 'A. FIKRI',
                          fg: fg,
                          alignEnd: false,
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            _CardMetaColumn(
                              label: 'EXP',
                              value: '09/28',
                              fg: fg,
                              alignEnd: true,
                            ),
                            const SizedBox(width: OrionSpacing.space16),
                            _CardMetaColumn(
                              label: 'CVV',
                              value: showDetails ? '842' : '•••',
                              fg: fg,
                              alignEnd: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardMetaColumn extends StatelessWidget {
  const _CardMetaColumn({
    required this.label,
    required this.value,
    required this.fg,
    required this.alignEnd,
  });

  final String label;
  final String value;
  final Color fg;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: 10.0,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.8,
            color: fg,
          ),
        ),
        const SizedBox(height: 2.0),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.0,
            fontWeight: FontWeight.w700,
            color: fg,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _CardPatternPainter extends CustomPainter {
  const _CardPatternPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.14),
      size.width * 0.34,
      stroke,
    );
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.14),
      size.width * 0.52,
      stroke,
    );
  }

  @override
  bool shouldRepaint(_CardPatternPainter oldDelegate) =>
      accent != oldDelegate.accent;
}
