import 'package:flutter/material.dart';

import 'package:orion_ui_example/examples/stays/state/stays_models.dart';

const List<String> kStayCategories = <String>[
  'All',
  'Beachfront',
  'Cabins',
  'Design',
  'City',
];

const List<String> kStayPropertyTypes = <String>[
  'Any',
  'Home',
  'Cabin',
  'Villa',
];

const List<String> kFilterAmenities = <String>[
  'Pool',
  'Ocean view',
  'Fast Wi-Fi',
  'Workspace',
  'Kitchen',
  'Self check-in',
  'Sauna',
];

const List<DestinationSpot> kSeedDestinations = <DestinationSpot>[
  DestinationSpot(
    id: 'bali',
    city: 'Bali',
    vibe: 'Cliffside surf',
    scene: StayArtworkScene.cliffsideVilla,
  ),
  DestinationSpot(
    id: 'kyoto',
    city: 'Kyoto',
    vibe: 'Temple lanes',
    scene: StayArtworkScene.kyotoMachiya,
  ),
  DestinationSpot(
    id: 'tromso',
    city: 'Tromsø',
    vibe: 'Arctic fjords',
    scene: StayArtworkScene.nordicAFrame,
  ),
  DestinationSpot(
    id: 'amalfi',
    city: 'Amalfi',
    vibe: 'Lemon terraces',
    scene: StayArtworkScene.amalfiTerrace,
  ),
  DestinationSpot(
    id: 'amsterdam',
    city: 'Amsterdam',
    vibe: 'Canal lofts',
    scene: StayArtworkScene.canalLoft,
  ),
];

const StayHighlight _kFreeCancel = StayHighlight(
  icon: Icons.event_available_outlined,
  title: 'Free cancellation',
  subtitle: 'Full refund if plans change up to 48 hours before arrival.',
);
const StayHighlight _kSelfCheckIn = StayHighlight(
  icon: Icons.key_outlined,
  title: 'Self check-in',
  subtitle: 'Check yourself in effortlessly with the smart keypad.',
);
const StayAmenity _kPool = StayAmenity(
  id: 'Pool',
  label: 'Private heated pool',
  icon: Icons.pool_rounded,
);
const StayAmenity _kOcean = StayAmenity(
  id: 'Ocean view',
  label: 'Panoramic water view',
  icon: Icons.waves_rounded,
);
const StayAmenity _kWifi = StayAmenity(
  id: 'Fast Wi-Fi',
  label: 'Fast fiber Wi-Fi',
  icon: Icons.wifi_rounded,
);
const StayAmenity _kWork = StayAmenity(
  id: 'Workspace',
  label: 'Dedicated sunlit workspace',
  icon: Icons.desk_outlined,
);
const StayAmenity _kKitchen = StayAmenity(
  id: 'Kitchen',
  label: 'Full kitchen & coffee bar',
  icon: Icons.kitchen_outlined,
);
const StayAmenity _kKey = StayAmenity(
  id: 'Self check-in',
  label: 'Smart lock self check-in',
  icon: Icons.key_outlined,
);
const StayAmenity _kSauna = StayAmenity(
  id: 'Sauna',
  label: 'Private cedar sauna / bath',
  icon: Icons.hot_tub_outlined,
);

const List<StayListing> kSeedStays = <StayListing>[
  StayListing(
    id: 'uluwatu-villa',
    title: 'Cliffside Glass Villa',
    location: 'Uluwatu, Bali',
    destination: 'Bali',
    category: 'Beachfront',
    propertyType: 'Villa',
    nightlyRate: 240,
    cleaningFee: 40,
    serviceFee: 25,
    rating: 4.98,
    reviewCount: 164,
    guestFavorite: true,
    maxGuests: 4,
    bedrooms: 2,
    beds: 2,
    baths: 2,
    instantBook: true,
    freeCancellation: true,
    hostName: 'Made Wijaya',
    isSuperhost: true,
    hostYears: 6,
    hostTotalReviews: 412,
    hostRating: 4.97,
    hostNote:
        'Architect and surfer based in Bukit. Happy to arrange scooter delivery and sunrise surf guides.',
    coHosts: <String>['Putu Sari', 'Kadek Arya'],
    scene: StayArtworkScene.cliffsideVilla,
    photoCount: 4,
    description:
        'Perched above limestone sea cliffs, this cantilevered teak-and-glass villa opens straight onto a heated saltwater infinity pool. Floor-to-ceiling pocket doors frame Indian Ocean sunsets while keeping the living pavilion breezy all afternoon.',
    highlights: <StayHighlight>[
      _kSelfCheckIn,
      StayHighlight(
        icon: Icons.pool_rounded,
        title: 'Private infinity pool',
        subtitle: 'Heated saltwater lap pool overlooking Uluwatu reefs.',
      ),
      _kFreeCancel,
    ],
    sleepSpots: <StaySleepSpot>[
      StaySleepSpot(
        room: 'Bedroom 1',
        bedSummary: '1 king bed · Ocean terrace',
        icon: Icons.king_bed_outlined,
      ),
      StaySleepSpot(
        room: 'Bedroom 2',
        bedSummary: '1 queen bed · Garden patio',
        icon: Icons.bed_outlined,
      ),
    ],
    amenities: <StayAmenity>[_kPool, _kOcean, _kWifi, _kWork, _kKitchen, _kKey],
    cancellationPolicy:
        'Free cancellation up to 48 hours before check-in; 50% refund of remaining nights thereafter.',
    houseRules: <String>[
      'Check-in after 3:00 PM · Checkout before 11:00 AM',
      '4 guests maximum · Quiet hours after 10:00 PM',
      'No smoking indoors · Pool towels provided daily',
    ],
  ),
  StayListing(
    id: 'kyoto-cedar-house',
    title: 'Misty Cedar Machiya',
    location: 'Higashiyama, Kyoto',
    destination: 'Kyoto',
    category: 'Design',
    propertyType: 'Home',
    nightlyRate: 195,
    cleaningFee: 30,
    serviceFee: 20,
    rating: 4.96,
    reviewCount: 128,
    guestFavorite: true,
    maxGuests: 4,
    bedrooms: 2,
    beds: 3,
    baths: 1,
    instantBook: true,
    freeCancellation: true,
    hostName: 'Kenji Sato',
    isSuperhost: true,
    hostYears: 8,
    hostTotalReviews: 538,
    hostRating: 4.95,
    hostNote:
        'Furniture maker restoring century-old Kyoto townhouses with quiet cedar joinery and moss gardens.',
    coHosts: <String>['Hana Mori', 'Ren Tanaka'],
    scene: StayArtworkScene.kyotoMachiya,
    photoCount: 4,
    description:
        'Restored 1920s cedar townhouse tucked down a quiet stone lane near Kiyomizu-dera. Features hand-plastered walls, a hinoki cypress soaking tub looking onto a private moss courtyard, and heated tatami flooring.',
    highlights: <StayHighlight>[
      StayHighlight(
        icon: Icons.spa_outlined,
        title: 'Hinoki soaking bath',
        subtitle: 'Aromatic cypress tub facing the inner moss garden.',
      ),
      StayHighlight(
        icon: Icons.location_on_outlined,
        title: 'Quiet Higashiyama lane',
        subtitle: 'Walkable to tea houses, shrines, and morning bakeries.',
      ),
      _kFreeCancel,
    ],
    sleepSpots: <StaySleepSpot>[
      StaySleepSpot(
        room: 'Bedroom 1',
        bedSummary: '1 queen bed · Cedar loft',
        icon: Icons.king_bed_outlined,
      ),
      StaySleepSpot(
        room: 'Tatami room',
        bedSummary: '2 plush Japanese futons',
        icon: Icons.single_bed_outlined,
      ),
    ],
    amenities: <StayAmenity>[_kSauna, _kWifi, _kWork, _kKitchen, _kKey],
    cancellationPolicy:
        'Free cancellation up to 48 hours before arrival. Partial 50% refund applies for later changes.',
    houseRules: <String>[
      'Check-in after 3:00 PM · Checkout before 11:00 AM',
      'Please remove outdoor shoes in the genkan entryway',
      'Respect quiet neighborhood hours after 9:30 PM',
    ],
  ),
  StayListing(
    id: 'tromso-aurora-cabin',
    title: 'Fjord A-Frame Cabin',
    location: 'Kvaløya, Tromsø',
    destination: 'Tromsø',
    category: 'Cabins',
    propertyType: 'Cabin',
    nightlyRate: 215,
    cleaningFee: 35,
    serviceFee: 20,
    rating: 4.94,
    reviewCount: 92,
    guestFavorite: true,
    maxGuests: 3,
    bedrooms: 1,
    beds: 2,
    baths: 1,
    instantBook: false,
    freeCancellation: true,
    hostName: 'Astrid Lind',
    isSuperhost: true,
    hostYears: 5,
    hostTotalReviews: 241,
    hostRating: 4.96,
    hostNote:
        'Nordic cabin host and aurora photographer. I share live sky alerts each evening.',
    coHosts: <String>['Soren Holm'],
    scene: StayArtworkScene.nordicAFrame,
    photoCount: 4,
    description:
        'Timber-framed Nordic cabin facing north over calm arctic waters. Watch ribbons of aurora from the double-height glass gable, warm up beside the wood stove, and unwind in the shoreline cedar sauna.',
    highlights: <StayHighlight>[
      StayHighlight(
        icon: Icons.hot_tub_outlined,
        title: 'Wood-fired fjord sauna',
        subtitle: 'Private cedar sauna steps from the snowy shoreline.',
      ),
      StayHighlight(
        icon: Icons.nights_stay_outlined,
        title: 'Dark-sky aurora view',
        subtitle: 'Zero city glare with panoramic north-facing glass.',
      ),
      _kFreeCancel,
    ],
    sleepSpots: <StaySleepSpot>[
      StaySleepSpot(
        room: 'Mezzanine loft',
        bedSummary: '1 king bed · Skylight view',
        icon: Icons.king_bed_outlined,
      ),
      StaySleepSpot(
        room: 'Reading nook',
        bedSummary: '1 single daybed',
        icon: Icons.single_bed_outlined,
      ),
    ],
    amenities: <StayAmenity>[_kSauna, _kOcean, _kWifi, _kKitchen, _kKey],
    cancellationPolicy:
        'Free cancellation up to 48 hours before check-in. Weather delays accommodated flexibly.',
    houseRules: <String>[
      'Check-in after 4:00 PM · Checkout before 11:00 AM',
      'Firewood stacked outside the porch is free to use',
      'No pets inside the sauna deck',
    ],
  ),
  StayListing(
    id: 'amalfi-stone-terrace',
    title: 'Coastal Stone Terrace',
    location: 'Ravello, Amalfi',
    destination: 'Amalfi',
    category: 'Beachfront',
    propertyType: 'Villa',
    nightlyRate: 290,
    cleaningFee: 45,
    serviceFee: 30,
    rating: 4.97,
    reviewCount: 148,
    guestFavorite: false,
    maxGuests: 6,
    bedrooms: 3,
    beds: 3,
    baths: 2,
    instantBook: true,
    freeCancellation: true,
    hostName: 'Elena Conti',
    isSuperhost: true,
    hostYears: 7,
    hostTotalReviews: 490,
    hostRating: 4.98,
    hostNote:
        'Third-generation Ravello host. Fresh lemons from our pergola await every arrival.',
    coHosts: <String>['Marco Rossi', 'Giulia Bellini'],
    scene: StayArtworkScene.amalfiTerrace,
    photoCount: 4,
    description:
        'Vaulted whitewashed limestone villa draped in coastal bougainvillea and fragrant lemon trees. Spend slow mornings on the sun-drenched terrace looking across the Tyrrhenian horizon.',
    highlights: <StayHighlight>[
      StayHighlight(
        icon: Icons.wb_sunny_outlined,
        title: 'Panoramic lemon terrace',
        subtitle: 'Shaded pergola dining table facing the open sea.',
      ),
      StayHighlight(
        icon: Icons.pool_rounded,
        title: 'Plunge pool & sun deck',
        subtitle: 'Stone plunge pool carved right into the cliffside.',
      ),
      _kSelfCheckIn,
    ],
    sleepSpots: <StaySleepSpot>[
      StaySleepSpot(
        room: 'Primary suite',
        bedSummary: '1 king bed · Sea balcony',
        icon: Icons.king_bed_outlined,
      ),
      StaySleepSpot(
        room: 'Guest rooms 2 & 3',
        bedSummary: '2 queen beds · Vaulted ceilings',
        icon: Icons.bed_outlined,
      ),
    ],
    amenities: <StayAmenity>[_kPool, _kOcean, _kKitchen, _kWifi, _kKey],
    cancellationPolicy:
        'Free cancellation up to 48 hours prior to check-in with full service-fee refund.',
    houseRules: <String>[
      'Check-in after 3:00 PM · Checkout before 10:30 AM',
      '6 guests maximum · No parties or events',
      'Please close terrace umbrellas during coastal wind',
    ],
  ),
  StayListing(
    id: 'amsterdam-canal-loft',
    title: 'Sunlit Canal Loft',
    location: 'Jordaan, Amsterdam',
    destination: 'Amsterdam',
    category: 'City',
    propertyType: 'Home',
    nightlyRate: 175,
    cleaningFee: 25,
    serviceFee: 18,
    rating: 4.91,
    reviewCount: 204,
    guestFavorite: false,
    maxGuests: 2,
    bedrooms: 1,
    beds: 1,
    baths: 1,
    instantBook: true,
    freeCancellation: false,
    hostName: 'Bram de Vries',
    isSuperhost: false,
    hostYears: 4,
    hostTotalReviews: 204,
    hostRating: 4.91,
    hostNote:
        'Industrial designer living downstairs. Two city bicycles are parked out front for your stay.',
    coHosts: <String>['Lotte Bakker'],
    scene: StayArtworkScene.canalLoft,
    photoCount: 4,
    description:
        'Bright top-floor canal residence with original oak beams, steel-framed windows, and a quiet south-facing reading alcove steps from Jordaan galleries and coffee bars.',
    highlights: <StayHighlight>[
      StayHighlight(
        icon: Icons.directions_bike_outlined,
        title: 'Two Dutch bikes included',
        subtitle: 'Explore Vondelpark and canal rings like a local.',
      ),
      StayHighlight(
        icon: Icons.desk_outlined,
        title: 'Studio-grade workspace',
        subtitle: 'Ergonomic chair, 4K monitor, and 500 Mbps fiber.',
      ),
      _kSelfCheckIn,
    ],
    sleepSpots: <StaySleepSpot>[
      StaySleepSpot(
        room: 'Loft bedroom',
        bedSummary: '1 queen bed · Canal skylight',
        icon: Icons.king_bed_outlined,
      ),
    ],
    amenities: <StayAmenity>[_kWifi, _kWork, _kKitchen, _kKey],
    cancellationPolicy:
        'Moderate policy: full refund up to 5 days before check-in; 50% refund thereafter.',
    houseRules: <String>[
      'Check-in after 2:00 PM · Checkout before 11:00 AM',
      '2 guests maximum · Historic Dutch stairs (3rd floor)',
      'Lock bicycles to the canal railing overnight',
    ],
  ),
  StayListing(
    id: 'ubud-glass-pavilion',
    title: 'Forest Glass Pavilion',
    location: 'Sayan, Bali',
    destination: 'Bali',
    category: 'Design',
    propertyType: 'Cabin',
    nightlyRate: 165,
    cleaningFee: 25,
    serviceFee: 18,
    rating: 4.95,
    reviewCount: 116,
    guestFavorite: true,
    maxGuests: 2,
    bedrooms: 1,
    beds: 1,
    baths: 1,
    instantBook: true,
    freeCancellation: true,
    hostName: 'Nadia Kusuma',
    isSuperhost: true,
    hostYears: 5,
    hostTotalReviews: 310,
    hostRating: 4.94,
    hostNote:
        'Botanical designer welcoming slow travelers and writers seeking misty jungle quiet.',
    coHosts: <String>['Bima Pratama', 'Ayu Lestari'],
    scene: StayArtworkScene.forestGlass,
    photoCount: 4,
    description:
        'Minimalist blackened-steel and glass sanctuary hovering above the Ayung river valley. Wake to birdsong drifting through rainforest ferns and soak beneath open jungle skies.',
    highlights: <StayHighlight>[
      StayHighlight(
        icon: Icons.park_outlined,
        title: 'Rainforest canopy deck',
        subtitle: 'Private wrap-around timber deck over Sayan ridge.',
      ),
      StayHighlight(
        icon: Icons.wifi_rounded,
        title: 'Work-ready retreat',
        subtitle: 'Quiet acoustic glazing with dedicated fiber line.',
      ),
      _kFreeCancel,
    ],
    sleepSpots: <StaySleepSpot>[
      StaySleepSpot(
        room: 'Glass suite',
        bedSummary: '1 king bed · Canopy views',
        icon: Icons.king_bed_outlined,
      ),
    ],
    amenities: <StayAmenity>[_kPool, _kWifi, _kWork, _kKitchen, _kKey],
    cancellationPolicy:
        'Free cancellation up to 48 hours before arrival for a full refund.',
    houseRules: <String>[
      'Check-in after 3:00 PM · Checkout before 11:00 AM',
      '2 guests maximum · Adults-only quiet sanctuary',
      'Keep sliding screens closed after dusk',
    ],
  ),
];

DateTimeRange defaultStayDateRange() {
  final DateTime now = DateTime.now();
  final DateTime start = DateTime(now.year, now.month, now.day + 10);
  return DateTimeRange(start: start, end: start.add(const Duration(days: 2)));
}

List<StayBooking> createSeedBookings() {
  final DateTime now = DateTime.now();
  final DateTime start = DateTime(now.year, now.month, now.day + 18);
  final StayListing kyoto = kSeedStays[1];
  return <StayBooking>[
    StayBooking(
      id: 'bk-seed-kyoto',
      stayId: kyoto.id,
      stayTitle: kyoto.title,
      location: kyoto.location,
      hostName: kyoto.hostName,
      scene: kyoto.scene,
      range: DateTimeRange(
        start: start,
        end: start.add(const Duration(days: 3)),
      ),
      guests: 2,
      totalPaid: kyoto.totalWithFees(3),
      confirmationCode: 'HM8K2Q9',
    ),
  ];
}

List<InboxThread> createSeedThreads() => const <InboxThread>[
  InboxThread(
    id: 'thread-kenji',
    hostName: 'Kenji Sato',
    stayTitle: 'Misty Cedar Machiya',
    dateSummary: 'Upcoming · 3 nights',
    unread: true,
    archived: false,
    messages: <InboxMessage>[
      InboxMessage(
        id: 'm1',
        sender: 'Kenji Sato',
        text:
            'Welcome! The cypress bath is warmed for your arrival and keypad code 4821 activates at 3 PM.',
        timestamp: '10:24 AM',
        isMe: false,
      ),
    ],
  ),
  InboxThread(
    id: 'thread-made',
    hostName: 'Made Wijaya',
    stayTitle: 'Cliffside Glass Villa',
    dateSummary: 'Inquiry · Uluwatu',
    unread: true,
    archived: false,
    messages: <InboxMessage>[
      InboxMessage(
        id: 'm2',
        sender: 'Made Wijaya',
        text:
            'Early bag drop at 11 AM works well. Let me know if you would like airport pickup arranged.',
        timestamp: 'Yesterday',
        isMe: false,
      ),
    ],
  ),
  InboxThread(
    id: 'thread-astrid',
    hostName: 'Astrid Lind',
    stayTitle: 'Fjord A-Frame Cabin',
    dateSummary: 'Saved · Tromsø',
    unread: false,
    archived: false,
    messages: <InboxMessage>[
      InboxMessage(
        id: 'm3',
        sender: 'Astrid Lind',
        text:
            'Clear skies forecast all week—the aurora outlook over Kvaløya is especially strong right now.',
        timestamp: 'Tue',
        isMe: false,
      ),
    ],
  ),
  InboxThread(
    id: 'thread-elena',
    hostName: 'Elena Conti',
    stayTitle: 'Coastal Stone Terrace',
    dateSummary: 'Past trip · Ravello',
    unread: false,
    archived: false,
    messages: <InboxMessage>[
      InboxMessage(
        id: 'm4',
        sender: 'Elena Conti',
        text:
            'Thank you for leaving the villa spotless! Always happy to host you again in Ravello.',
        timestamp: 'Nov 18',
        isMe: false,
      ),
    ],
  ),
];
