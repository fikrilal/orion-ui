import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/stays/state/stays_controller.dart';
import 'package:orion_ui_example/examples/stays/state/stays_models.dart';
import 'package:orion_ui_example/examples/stays/widgets/stay_artwork.dart';

/// Calm Trips tab displaying upcoming reservations, check-in progress,
/// and destructive cancellation confirmation dialogs.
class StaysTripsScreen extends StatelessWidget {
  const StaysTripsScreen({
    super.key,
    required this.controller,
    required this.toastController,
  });

  final StaysController controller;
  final OrionToastController toastController;

  void _checkIn(StayBooking booking) {
    controller.completeCheckIn(booking.id);
    OrionToast.success(
      'Checked in',
      description: 'Keyless access unlocked for ${booking.stayTitle}',
      controller: toastController,
    );
  }

  Future<void> _confirmCancel(BuildContext context, StayBooking booking) async {
    final bool confirmed = await showOrionConfirmDialog(
      context: context,
      title: 'Cancel reservation?',
      message:
          'Your booking at ${booking.stayTitle} (${formatStayDateRange(booking.range)}) will be refunded in full.',
      confirmLabel: 'Cancel trip',
      cancelLabel: 'Keep trip',
      isDestructive: true,
      useRootNavigator: false,
    );
    if (!context.mounted || !confirmed) return;
    controller.cancelBooking(booking.id);
    OrionToast.info(
      'Reservation cancelled',
      description: '${booking.stayTitle} removed from Trips',
      controller: toastController,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double width = MediaQuery.sizeOf(context).width;
    final bool isWide = width >= 760.0;
    final double hPad = isWide ? 24.0 : 16.0;
    final List<StayBooking> bookings = controller.upcomingBookings;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        hPad,
        safe.top + 20.0,
        hPad,
        safe.bottom + 112.0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Trips',
                style: TextStyle(
                  fontSize: 28.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                bookings.isEmpty
                    ? 'No upcoming reservations'
                    : '${bookings.length} upcoming reservation${bookings.length == 1 ? '' : 's'}',
                style: TextStyle(
                  fontSize: 13.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24.0),
              if (bookings.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 56.0),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        Icons.luggage_outlined,
                        size: 38.0,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: OrionSpacing.space12),
                      Text(
                        'No trips booked yet',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        'Explore stays and reserve your next getaway.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.0,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: OrionSpacing.space20),
                      OrionButton(
                        label: 'Explore stays',
                        variant: OrionButtonVariant.bordered,
                        size: OrionButtonSize.small,
                        onPressed: () => controller.setActiveTab(0),
                      ),
                    ],
                  ),
                )
              else
                for (int i = 0; i < bookings.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: OrionSpacing.space20),
                  _TripReservationCard(
                    booking: bookings[i],
                    onCheckIn: () => _checkIn(bookings[i]),
                    onCancel: () => _confirmCancel(context, bookings[i]),
                  ),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TripReservationCard extends StatelessWidget {
  const _TripReservationCard({
    required this.booking,
    required this.onCheckIn,
    required this.onCancel,
  });

  final StayBooking booking;
  final VoidCallback onCheckIn;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final int nights = stayNights(booking.range);

    return Container(
      padding: const EdgeInsets.all(OrionSpacing.space16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainer : scheme.surface,
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: isDark
            ? const <BoxShadow>[]
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0E000000),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 152.0,
            child: StayArtworkFrame(
              scene: booking.scene,
              borderRadius: BorderRadius.circular(OrionRadii.radius12),
            ),
          ),
          const SizedBox(height: OrionSpacing.space16),
          Wrap(
            spacing: OrionSpacing.space8,
            runSpacing: 6.0,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              OrionBadge(
                label: booking.confirmationCode,
                variant: OrionBadgeVariant.outline,
                size: OrionBadgeSize.small,
              ),
              OrionBadge(
                label: booking.checkedIn ? 'Checked in' : 'Confirmed',
                variant: booking.checkedIn
                    ? OrionBadgeVariant.primary
                    : OrionBadgeVariant.neutral,
                size: OrionBadgeSize.small,
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          Text(
            booking.stayTitle,
            style: TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 2.0),
          Text(
            '${booking.location} · Hosted by ${booking.hostName}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13.0, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: OrionSpacing.space12),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${formatStayDateRange(booking.range)} · $nights night${nights == 1 ? '' : 's'} · ${booking.guests} guest${booking.guests == 1 ? '' : 's'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: OrionSpacing.space8),
              Text(
                formatStayCurrency(booking.totalPaid),
                style: TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: OrionSpacing.space16),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  booking.checkedIn
                      ? 'Check-in complete · Keypad active'
                      : 'Check-in readiness',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                booking.checkedIn ? '100%' : '65%',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: OrionSpacing.space8),
          OrionLinearProgress(
            value: booking.checkedIn ? 1.0 : 0.65,
            semanticLabel: 'Check-in readiness',
          ),
          const SizedBox(height: OrionSpacing.space16),
          Row(
            children: <Widget>[
              Expanded(
                child: OrionButton(
                  key: ValueKey<String>('stays-checkin-${booking.id}'),
                  label: booking.checkedIn ? 'Checked in' : 'Check in',
                  variant: booking.checkedIn
                      ? OrionButtonVariant.bordered
                      : OrionButtonVariant.solid,
                  size: OrionButtonSize.medium,
                  isExpanded: true,
                  onPressed: booking.checkedIn ? null : onCheckIn,
                ),
              ),
              const SizedBox(width: OrionSpacing.space12),
              OrionButton(
                key: ValueKey<String>('stays-cancel-${booking.id}'),
                label: 'Cancel',
                variant: OrionButtonVariant.bordered,
                size: OrionButtonSize.medium,
                style: OrionButtonStyle.from(
                  foregroundColor: scheme.error,
                  borderColor: scheme.outlineVariant,
                ),
                onPressed: onCancel,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
