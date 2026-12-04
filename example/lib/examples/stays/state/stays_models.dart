import 'package:flutter/material.dart';

/// Offline architectural & destination scenes painted by `StayArtworkFrame`.
enum StayArtworkScene {
  cliffsideVilla,
  kyotoMachiya,
  nordicAFrame,
  amalfiTerrace,
  canalLoft,
  forestGlass,
}

/// Curated destination card displayed in the Explore carousel.
@immutable
class DestinationSpot {
  const DestinationSpot({
    required this.id,
    required this.city,
    required this.vibe,
    required this.scene,
  });

  final String id;
  final String city;
  final String vibe;
  final StayArtworkScene scene;
}

/// Quiet highlight row displayed near the top of `StayDetailScreen`.
@immutable
class StayHighlight {
  const StayHighlight({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;
}

/// Sleeping arrangement card shown under "Where you'll sleep".
@immutable
class StaySleepSpot {
  const StaySleepSpot({
    required this.room,
    required this.bedSummary,
    required this.icon,
  });

  final String room;
  final String bedSummary;
  final IconData icon;
}

/// Amenity offered by a stay listing.
@immutable
class StayAmenity {
  const StayAmenity({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;
}

/// Complete architectural stay listing.
@immutable
class StayListing {
  const StayListing({
    required this.id,
    required this.title,
    required this.location,
    required this.destination,
    required this.category,
    required this.propertyType,
    required this.nightlyRate,
    required this.cleaningFee,
    required this.serviceFee,
    required this.rating,
    required this.reviewCount,
    required this.guestFavorite,
    required this.maxGuests,
    required this.bedrooms,
    required this.beds,
    required this.baths,
    required this.instantBook,
    required this.freeCancellation,
    required this.hostName,
    required this.isSuperhost,
    required this.hostYears,
    required this.hostTotalReviews,
    required this.hostRating,
    required this.hostNote,
    required this.coHosts,
    required this.scene,
    required this.photoCount,
    required this.description,
    required this.highlights,
    required this.sleepSpots,
    required this.amenities,
    required this.cancellationPolicy,
    required this.houseRules,
  });

  final String id;
  final String title;
  final String location;
  final String destination;
  final String category;
  final String propertyType;
  final int nightlyRate;
  final int cleaningFee;
  final int serviceFee;
  final double rating;
  final int reviewCount;
  final bool guestFavorite;
  final int maxGuests;
  final int bedrooms;
  final int beds;
  final int baths;
  final bool instantBook;
  final bool freeCancellation;
  final String hostName;
  final bool isSuperhost;
  final int hostYears;
  final int hostTotalReviews;
  final double hostRating;
  final String hostNote;
  final List<String> coHosts;
  final StayArtworkScene scene;
  final int photoCount;
  final String description;
  final List<StayHighlight> highlights;
  final List<StaySleepSpot> sleepSpots;
  final List<StayAmenity> amenities;
  final String cancellationPolicy;
  final List<String> houseRules;

  /// Total price including cleaning and service fees for [nights].
  int totalWithFees(int nights) =>
      nightlyRate * nights + cleaningFee + serviceFee;
}

/// Confirmed reservation managed in the Trips tab.
@immutable
class StayBooking {
  const StayBooking({
    required this.id,
    required this.stayId,
    required this.stayTitle,
    required this.location,
    required this.hostName,
    required this.scene,
    required this.range,
    required this.guests,
    required this.totalPaid,
    required this.confirmationCode,
    this.checkedIn = false,
  });

  final String id;
  final String stayId;
  final String stayTitle;
  final String location;
  final String hostName;
  final StayArtworkScene scene;
  final DateTimeRange range;
  final int guests;
  final int totalPaid;
  final String confirmationCode;
  final bool checkedIn;

  StayBooking copyWith({bool? checkedIn}) {
    return StayBooking(
      id: id,
      stayId: stayId,
      stayTitle: stayTitle,
      location: location,
      hostName: hostName,
      scene: scene,
      range: range,
      guests: guests,
      totalPaid: totalPaid,
      confirmationCode: confirmationCode,
      checkedIn: checkedIn ?? this.checkedIn,
    );
  }
}

/// Single message inside a host conversation thread.
@immutable
class InboxMessage {
  const InboxMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    required this.isMe,
  });

  final String id;
  final String sender;
  final String text;
  final String timestamp;
  final bool isMe;
}

/// Host message thread rendered in the Messages tab.
@immutable
class InboxThread {
  const InboxThread({
    required this.id,
    required this.hostName,
    required this.stayTitle,
    required this.dateSummary,
    required this.unread,
    required this.archived,
    required this.messages,
  });

  final String id;
  final String hostName;
  final String stayTitle;
  final String dateSummary;
  final bool unread;
  final bool archived;
  final List<InboxMessage> messages;

  InboxMessage get latestMessage => messages.last;

  InboxThread copyWith({
    bool? unread,
    bool? archived,
    List<InboxMessage>? messages,
  }) {
    return InboxThread(
      id: id,
      hostName: hostName,
      stayTitle: stayTitle,
      dateSummary: dateSummary,
      unread: unread ?? this.unread,
      archived: archived ?? this.archived,
      messages: messages ?? this.messages,
    );
  }
}

/// Filter criteria edited in the multi-detent Filters sheet.
@immutable
class StaysFilter {
  const StaysFilter({
    this.minPrice = kMinNightlyPrice,
    this.maxPrice = kMaxNightlyPrice,
    this.propertyType = 'Any',
    this.instantBookOnly = false,
    this.freeCancellationOnly = false,
    this.superhostOnly = false,
    this.amenities = const <String>{},
  });

  static const double kMinNightlyPrice = 100.0;
  static const double kMaxNightlyPrice = 400.0;

  final double minPrice;
  final double maxPrice;
  final String propertyType;
  final bool instantBookOnly;
  final bool freeCancellationOnly;
  final bool superhostOnly;
  final Set<String> amenities;

  int get activeCount {
    int count = 0;
    if (minPrice > kMinNightlyPrice || maxPrice < kMaxNightlyPrice) count++;
    if (propertyType != 'Any') count++;
    if (instantBookOnly) count++;
    if (freeCancellationOnly) count++;
    if (superhostOnly) count++;
    count += amenities.length;
    return count;
  }

  bool get isDefault => activeCount == 0;

  StaysFilter copyWith({
    double? minPrice,
    double? maxPrice,
    String? propertyType,
    bool? instantBookOnly,
    bool? freeCancellationOnly,
    bool? superhostOnly,
    Set<String>? amenities,
  }) {
    return StaysFilter(
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      propertyType: propertyType ?? this.propertyType,
      instantBookOnly: instantBookOnly ?? this.instantBookOnly,
      freeCancellationOnly: freeCancellationOnly ?? this.freeCancellationOnly,
      superhostOnly: superhostOnly ?? this.superhostOnly,
      amenities: amenities ?? this.amenities,
    );
  }
}

const List<String> _kShortMonths = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Returns at least 1 night for a given [DateTimeRange].
int stayNights(DateTimeRange range) {
  final int days = range.duration.inDays;
  return days < 1 ? 1 : days;
}

/// Formats a compact range like `Apr 12 – 14` or `Apr 29 – May 2`.
String formatStayDateRange(DateTimeRange range) {
  final DateTime start = range.start;
  final DateTime end = range.end;
  final String startMonth = _kShortMonths[start.month - 1];
  final String endMonth = _kShortMonths[end.month - 1];
  if (start.month == end.month && start.year == end.year) {
    return '$startMonth ${start.day} – ${end.day}';
  }
  return '$startMonth ${start.day} – $endMonth ${end.day}';
}

/// Formats an integer USD price with thousands separators (e.g. `$1,240`).
String formatStayCurrency(int amount) {
  final String raw = amount.abs().toString();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < raw.length; i++) {
    final int fromRight = raw.length - i;
    if (i > 0 && fromRight % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(raw[i]);
  }
  return amount < 0 ? '-\$$buffer' : '\$$buffer';
}
