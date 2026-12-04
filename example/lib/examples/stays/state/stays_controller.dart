import 'package:flutter/material.dart';

import 'package:orion_ui_example/examples/stays/state/stays_models.dart';
import 'package:orion_ui_example/examples/stays/state/stays_seed_data.dart';

/// Reactive state controller shared across all 4 tabs and modals of the
/// Airbnb-inspired Stays example app.
class StaysController extends ChangeNotifier {
  StaysController()
    : _dateRange = defaultStayDateRange(),
      _bookings = createSeedBookings(),
      _threads = createSeedThreads();

  int _activeTab = 0;
  String _searchQuery = '';
  String? _selectedDestination;
  String _selectedCategory = 'All';
  DateTimeRange _dateRange;
  int _guests = 2;
  StaysFilter _filter = const StaysFilter();
  bool _includeFeesInTotal = true;
  final Set<String> _savedIds = <String>{'uluwatu-villa', 'kyoto-cedar-house'};
  final List<StayBooking> _bookings;
  final List<InboxThread> _threads;
  int _bookingCounter = 1;
  int _messageCounter = 100;

  int get activeTab => _activeTab;
  String get searchQuery => _searchQuery;
  String? get selectedDestination => _selectedDestination;
  String get selectedCategory => _selectedCategory;
  DateTimeRange get dateRange => _dateRange;
  int get nights => stayNights(_dateRange);
  int get guests => _guests;
  StaysFilter get filter => _filter;
  bool get includeFeesInTotal => _includeFeesInTotal;
  Set<String> get savedIds => Set<String>.unmodifiable(_savedIds);
  List<StayBooking> get upcomingBookings =>
      List<StayBooking>.unmodifiable(_bookings);
  List<InboxThread> get visibleThreads => List<InboxThread>.unmodifiable(
    _threads.where((InboxThread t) => !t.archived),
  );

  int get unreadCount =>
      _threads.where((InboxThread t) => !t.archived && t.unread).length;

  bool get hasActiveExploreFilter =>
      _searchQuery.trim().isNotEmpty ||
      _selectedDestination != null ||
      _selectedCategory != 'All' ||
      _guests != 2 ||
      !_filter.isDefault;

  bool isSaved(String stayId) => _savedIds.contains(stayId);

  List<StayListing> get savedStays => kSeedStays
      .where((StayListing stay) => _savedIds.contains(stay.id))
      .toList(growable: false);

  List<StayListing> get filteredStays => _applyFilters(
    filter: _filter,
    query: _searchQuery,
    destination: _selectedDestination,
    category: _selectedCategory,
    guests: _guests,
  );

  /// Live count for the Filters sheet CTA without mutating active state.
  int countMatching(StaysFilter candidateFilter) => _applyFilters(
    filter: candidateFilter,
    query: _searchQuery,
    destination: _selectedDestination,
    category: _selectedCategory,
    guests: _guests,
  ).length;

  /// Formats the single price + rating line displayed under a StayCard.
  String cardPriceLine(StayListing stay) {
    final String rating = '★ ${stay.rating.toStringAsFixed(2)}';
    if (_includeFeesInTotal) {
      final int total = stay.totalWithFees(nights);
      final String unit = nights == 1 ? '1 night' : '$nights nights';
      return '${formatStayCurrency(total)} for $unit · $rating';
    }
    return '${formatStayCurrency(stay.nightlyRate)} / night · $rating';
  }

  /// Compact summary label displayed in the floating Explore search pill.
  String get searchPillSummary {
    final String where = _searchQuery.trim().isNotEmpty
        ? _searchQuery.trim()
        : (_selectedDestination ?? '');
    if (where.isEmpty && _guests == 2 && _dateRange == defaultStayDateRange()) {
      return '';
    }
    final String place = where.isEmpty ? 'Anywhere' : where;
    final String dates = formatStayDateRange(_dateRange);
    final String guestLabel = _guests == 1 ? '1 guest' : '$_guests guests';
    return '$place · $dates · $guestLabel';
  }

  void setActiveTab(int index) {
    final int clamped = index.clamp(0, 3);
    if (_activeTab == clamped) return;
    _activeTab = clamped;
    notifyListeners();
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void toggleDestination(String city) {
    _selectedDestination = _selectedDestination == city ? null : city;
    if (_selectedDestination != null) {
      _searchQuery = '';
    }
    notifyListeners();
  }

  void updateSearch({
    required String query,
    required String? destination,
    required DateTimeRange range,
    required int guests,
  }) {
    _searchQuery = query.trim();
    _selectedDestination = destination;
    _dateRange = range;
    _guests = guests.clamp(1, 6);
    notifyListeners();
  }

  void setDateRange(DateTimeRange range) {
    _dateRange = range;
    notifyListeners();
  }

  void setGuests(int count) {
    final int clamped = count.clamp(1, 6);
    if (_guests == clamped) return;
    _guests = clamped;
    notifyListeners();
  }

  void setFilter(StaysFilter next) {
    _filter = next;
    notifyListeners();
  }

  void resetAllFilters() {
    _searchQuery = '';
    _selectedDestination = null;
    _selectedCategory = 'All';
    _guests = 2;
    _filter = const StaysFilter();
    notifyListeners();
  }

  bool toggleIncludeFees() {
    _includeFeesInTotal = !_includeFeesInTotal;
    notifyListeners();
    return _includeFeesInTotal;
  }

  bool toggleSaved(String stayId) {
    final bool nowSaved;
    if (_savedIds.contains(stayId)) {
      _savedIds.remove(stayId);
      nowSaved = false;
    } else {
      _savedIds.add(stayId);
      nowSaved = true;
    }
    notifyListeners();
    return nowSaved;
  }

  StayBooking createBooking({
    required StayListing stay,
    required DateTimeRange range,
    required int guests,
    required int totalPaid,
  }) {
    _bookingCounter++;
    final String code = 'HM${70 + _bookingCounter}R${stay.id.length}X';
    final StayBooking booking = StayBooking(
      id: 'bk-$_bookingCounter-${stay.id}',
      stayId: stay.id,
      stayTitle: stay.title,
      location: stay.location,
      hostName: stay.hostName,
      scene: stay.scene,
      range: range,
      guests: guests,
      totalPaid: totalPaid,
      confirmationCode: code,
    );
    _bookings.insert(0, booking);
    _dateRange = range;
    _guests = guests.clamp(1, 6);
    _activeTab = 2;
    notifyListeners();
    return booking;
  }

  void completeCheckIn(String bookingId) {
    final int idx = _bookings.indexWhere((StayBooking b) => b.id == bookingId);
    if (idx < 0 || _bookings[idx].checkedIn) return;
    _bookings[idx] = _bookings[idx].copyWith(checkedIn: true);
    notifyListeners();
  }

  void cancelBooking(String bookingId) {
    final int before = _bookings.length;
    _bookings.removeWhere((StayBooking b) => b.id == bookingId);
    if (_bookings.length != before) {
      notifyListeners();
    }
  }

  void toggleThreadRead(String threadId) {
    final int idx = _threads.indexWhere((InboxThread t) => t.id == threadId);
    if (idx < 0) return;
    _threads[idx] = _threads[idx].copyWith(unread: !_threads[idx].unread);
    notifyListeners();
  }

  void markThreadRead(String threadId) {
    final int idx = _threads.indexWhere((InboxThread t) => t.id == threadId);
    if (idx < 0 || !_threads[idx].unread) return;
    _threads[idx] = _threads[idx].copyWith(unread: false);
    notifyListeners();
  }

  void archiveThread(String threadId) {
    final int idx = _threads.indexWhere((InboxThread t) => t.id == threadId);
    if (idx < 0 || _threads[idx].archived) return;
    _threads[idx] = _threads[idx].copyWith(archived: true, unread: false);
    notifyListeners();
  }

  void restoreThread(String threadId) {
    final int idx = _threads.indexWhere((InboxThread t) => t.id == threadId);
    if (idx < 0 || !_threads[idx].archived) return;
    _threads[idx] = _threads[idx].copyWith(archived: false);
    notifyListeners();
  }

  void sendReply(String threadId, String text) {
    final String clean = text.trim();
    if (clean.isEmpty) return;
    final int idx = _threads.indexWhere((InboxThread t) => t.id == threadId);
    if (idx < 0) return;
    _messageCounter++;
    final InboxThread thread = _threads[idx];
    final List<InboxMessage> updated = <InboxMessage>[
      ...thread.messages,
      InboxMessage(
        id: 'm-$_messageCounter',
        sender: 'You',
        text: clean,
        timestamp: 'Just now',
        isMe: true,
      ),
    ];
    _threads[idx] = thread.copyWith(unread: false, messages: updated);
    notifyListeners();
  }

  InboxThread? findThread(String threadId) {
    for (final InboxThread t in _threads) {
      if (t.id == threadId) return t;
    }
    return null;
  }

  List<StayListing> _applyFilters({
    required StaysFilter filter,
    required String query,
    required String? destination,
    required String category,
    required int guests,
  }) {
    final String needle = query.trim().toLowerCase();
    return kSeedStays
        .where((StayListing stay) {
          if (destination != null && stay.destination != destination) {
            return false;
          }
          if (needle.isNotEmpty) {
            final bool matchesText =
                stay.title.toLowerCase().contains(needle) ||
                stay.location.toLowerCase().contains(needle) ||
                stay.destination.toLowerCase().contains(needle) ||
                stay.category.toLowerCase().contains(needle);
            if (!matchesText) return false;
          }
          if (category != 'All') {
            final bool matchesCategory =
                stay.category == category ||
                (category == 'Cabins' && stay.propertyType == 'Cabin');
            if (!matchesCategory) return false;
          }
          if (stay.maxGuests < guests) return false;
          if (stay.nightlyRate < filter.minPrice ||
              stay.nightlyRate > filter.maxPrice) {
            return false;
          }
          if (filter.propertyType != 'Any' &&
              stay.propertyType != filter.propertyType) {
            return false;
          }
          if (filter.instantBookOnly && !stay.instantBook) return false;
          if (filter.freeCancellationOnly && !stay.freeCancellation) {
            return false;
          }
          if (filter.superhostOnly && !stay.isSuperhost) return false;
          if (filter.amenities.isNotEmpty) {
            final Set<String> stayAmenityIds = stay.amenities
                .map((StayAmenity a) => a.id)
                .toSet();
            for (final String req in filter.amenities) {
              if (!stayAmenityIds.contains(req)) return false;
            }
          }
          return true;
        })
        .toList(growable: false);
  }
}
