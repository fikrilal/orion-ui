import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/stays/state/stays_controller.dart';
import 'package:orion_ui_example/examples/stays/state/stays_models.dart';
import 'package:orion_ui_example/examples/stays/widgets/stay_artwork.dart';
import 'package:orion_ui_example/examples/stays/widgets/stay_detail_sections.dart';
import 'package:orion_ui_example/examples/stays/widgets/stay_guest_stepper.dart';

/// Pushed full-screen listing detail mirroring Airbnb's Listing Detail flow.
class StayDetailScreen extends StatefulWidget {
  const StayDetailScreen({
    super.key,
    required this.stay,
    required this.controller,
    required this.toastController,
  });

  final StayListing stay;
  final StaysController controller;
  final OrionToastController toastController;

  @override
  State<StayDetailScreen> createState() => _StayDetailScreenState();
}

class _StayDetailScreenState extends State<StayDetailScreen> {
  late DateTimeRange _range;
  late int _guests;
  int _photoIndex = 0;
  bool _descriptionExpanded = false;
  int? _expandedPolicy;
  bool _isReserving = false;

  @override
  void initState() {
    super.initState();
    _range = widget.controller.dateRange;
    _guests = widget.controller.guests.clamp(1, widget.stay.maxGuests);
  }

  Future<void> _pickDates() async {
    if (_isReserving) return;
    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(now.year, now.month, now.day);
    final DateTimeRange? picked = await showOrionDateRangePickerSheet(
      context: context,
      initialRange: _range,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 365)),
      minRangeDays: 2,
      title: 'Availability',
      startLabel: 'Check-in',
      endLabel: 'Checkout',
      confirmLabel: 'Save dates',
      useRootNavigator: false,
    );
    if (!mounted || _isReserving || picked == null) return;
    setState(() => _range = picked);
    widget.controller.setDateRange(picked);
  }

  Future<void> _handleReserve() async {
    if (_isReserving) return;
    final StayListing stay = widget.stay;
    final DateTimeRange range = _range;
    final int guests = _guests;
    final int total = stay.totalWithFees(stayNights(range));

    setState(() => _isReserving = true);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;

      widget.controller.createBooking(
        stay: stay,
        range: range,
        guests: guests,
        totalPaid: total,
      );
      if (ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
      OrionToast.success(
        'Reservation confirmed',
        description: '${stay.title} · ${formatStayDateRange(range)}',
        controller: widget.toastController,
      );
    } finally {
      if (mounted) {
        setState(() => _isReserving = false);
      }
    }
  }

  void _handleShare() {
    OrionToast.info(
      'Listing link copied',
      description: '${widget.stay.title} · ${widget.stay.location}',
      controller: widget.toastController,
    );
  }

  void _handleToggleSaved() {
    final bool saved = widget.controller.toggleSaved(widget.stay.id);
    OrionToast.info(
      saved ? 'Saved to Wishlists' : 'Removed from Wishlists',
      description: widget.stay.title,
      controller: widget.toastController,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final bool isWide = MediaQuery.sizeOf(context).width >= 760.0;
    final double heroHeight = isWide ? 340.0 : 276.0;
    final double hPad = isWide ? 28.0 : 20.0;
    final StayListing stay = widget.stay;
    final int nights = stayNights(_range);
    final int totalPrice = stay.totalWithFees(nights);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              child: Stack(
                children: <Widget>[
                  _buildHero(scheme, safe, heroHeight, stay),
                  Padding(
                    padding: EdgeInsets.only(top: heroHeight - 20.0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(OrionRadii.radius24),
                        ),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 760.0),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              hPad,
                              24.0,
                              hPad,
                              28.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                StayDetailHeader(stay: stay),
                                const StayDetailDivider(),
                                StayDetailFeatures(
                                  stay: stay,
                                  descriptionExpanded: _descriptionExpanded,
                                  onToggleDescription: () => setState(
                                    () => _descriptionExpanded =
                                        !_descriptionExpanded,
                                  ),
                                ),
                                const StayDetailDivider(),
                                StayDetailHostCard(stay: stay),
                                const StayDetailDivider(),
                                _buildAvailability(scheme, stay, nights),
                                const StayDetailDivider(),
                                _buildThingsToKnow(scheme, stay),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildReserveBar(scheme, safe, hPad, stay, nights, totalPrice),
        ],
      ),
    );
  }

  Widget _buildHero(
    ColorScheme scheme,
    EdgeInsets safe,
    double height,
    StayListing stay,
  ) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          GestureDetector(
            onTap: () => setState(
              () => _photoIndex = (_photoIndex + 1) % stay.photoCount,
            ),
            child: StayArtworkFrame(
              scene: stay.scene,
              variant: _photoIndex,
              showOutline: false,
            ),
          ),
          Positioned(
            top: safe.top + 8.0,
            left: 12.0,
            right: 12.0,
            child: Row(
              children: <Widget>[
                _HeroCircleButton(
                  key: const ValueKey<String>('stays-detail-back'),
                  icon: Icons.arrow_back_rounded,
                  semanticLabel: 'Back',
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const Spacer(),
                _HeroCircleButton(
                  key: const ValueKey<String>('stays-detail-share'),
                  icon: Icons.ios_share_rounded,
                  semanticLabel: 'Share listing',
                  onTap: _handleShare,
                ),
                const SizedBox(width: 6.0),
                ListenableBuilder(
                  listenable: widget.controller,
                  builder: (BuildContext ctx, Widget? _) {
                    final bool saved = widget.controller.isSaved(stay.id);
                    return _HeroCircleButton(
                      key: const ValueKey<String>('stays-detail-heart'),
                      icon: saved
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      backgroundColor: saved ? scheme.primary : null,
                      iconColor: saved ? scheme.onPrimary : null,
                      semanticLabel: saved
                          ? 'Remove from wishlists'
                          : 'Save to wishlists',
                      onTap: _handleToggleSaved,
                    );
                  },
                ),
              ],
            ),
          ),
          PositionedDirectional(
            end: 16.0,
            bottom: 30.0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0x99000000),
                borderRadius: BorderRadius.circular(OrionRadii.radius8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9.0,
                  vertical: 4.0,
                ),
                child: Text(
                  '${_photoIndex + 1} / ${stay.photoCount}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailability(ColorScheme scheme, StayListing stay, int nights) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        OrionPressable(
          key: const ValueKey<String>('stays-detail-dates'),
          onTap: _isReserving ? null : _pickDates,
          pressedScale: 0.99,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Availability',
                        style: TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3.0),
                      Text(
                        '${formatStayDateRange(_range)} · $nights night${nights == 1 ? '' : 's'}',
                        style: TextStyle(
                          fontSize: 14.0,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22.0,
                  color: scheme.onSurface,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: OrionSpacing.space12),
        StayGuestStepper(
          guests: _guests,
          maxGuests: stay.maxGuests,
          subtitle:
              '$_guests guest${_guests == 1 ? '' : 's'} · Max ${stay.maxGuests}',
          onChanged: (int value) => setState(() => _guests = value),
        ),
      ],
    );
  }

  Widget _buildThingsToKnow(ColorScheme scheme, StayListing stay) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Things to know',
          style: TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: OrionSpacing.space8),
        OrionAccordion(
          title: 'Cancellation policy',
          expanded: _expandedPolicy == 0,
          onExpandedChanged: (bool open) =>
              setState(() => _expandedPolicy = open ? 0 : null),
          child: Text(
            stay.cancellationPolicy,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        Container(height: 1.0, color: scheme.outlineVariant),
        OrionAccordion(
          title: 'House rules',
          expanded: _expandedPolicy == 1,
          onExpandedChanged: (bool open) =>
              setState(() => _expandedPolicy = open ? 1 : null),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < stay.houseRules.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: 6.0),
                Text(
                  '• ${stay.houseRules[i]}',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReserveBar(
    ColorScheme scheme,
    EdgeInsets safe,
    double hPad,
    StayListing stay,
    int nights,
    int totalPrice,
  ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760.0),
          child: Padding(
            padding: EdgeInsets.fromLTRB(hPad, 12.0, hPad, safe.bottom + 12.0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      OrionCounter(
                        value: totalPrice,
                        prefix: '\$',
                        thousandSeparator: ',',
                        textStyle: TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        'For $nights night${nights == 1 ? '' : 's'}'
                        '${stay.freeCancellation ? ' · Free cancellation' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: OrionSpacing.space12),
                OrionButton(
                  key: const ValueKey<String>('stays-reserve-cta'),
                  label: 'Reserve',
                  size: OrionButtonSize.large,
                  isLoading: _isReserving,
                  onPressed: _isReserving ? null : _handleReserve,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCircleButton extends StatelessWidget {
  const _HeroCircleButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.backgroundColor,
    this.iconColor,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: OrionPressable(
        onTap: onTap,
        pressedScale: 0.90,
        child: SizedBox(
          width: OrionSizing.minHitTarget,
          height: OrionSizing.minHitTarget,
          child: Center(
            child: Container(
              width: 36.0,
              height: 36.0,
              decoration: BoxDecoration(
                color:
                    backgroundColor ??
                    (isDark
                        ? scheme.surfaceContainerHigh.withValues(alpha: 0.90)
                        : scheme.surface.withValues(alpha: 0.92)),
                shape: BoxShape.circle,
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: 19.0,
                color: iconColor ?? scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
