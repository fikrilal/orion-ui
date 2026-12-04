import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:orion_ui_example/examples/transfers/state/transfers_models.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_seed_data.dart';

/// State controller for the Wise-inspired Transfers real-world example app.
///
/// Owns multi-currency wallet balances, live FX multipliers with a 750ms
/// refresh shimmer timer, validated calculator state, in-flight transfer
/// locking, transfer history archive/undo, virtual card controls, and
/// recurring schedules.
class TransfersController extends ChangeNotifier {
  TransfersController()
    : _balances = TransfersSeedData.initialBalances(),
      _recipients = List<Recipient>.of(TransfersSeedData.recipients),
      _transfers = TransfersSeedData.initialTransfers(),
      _schedules = TransfersSeedData.initialSchedules(),
      _recentCurrencies = <String>['USD', 'EUR', 'GBP', 'IDR'];

  static const double maxTransferAmount = 1e12;
  static const double _maxSafeCounterValue = 1e14;

  final Map<String, double> _balances;
  final List<Recipient> _recipients;
  final List<TransferRecord> _transfers;
  final List<ScheduledTransfer> _schedules;
  final List<String> _recentCurrencies;

  Timer? _fxTimer;
  int _fxTick = 0;
  double _fxMultiplier = 1.0;
  bool _isRefreshingFx = false;

  String _sourceCurrency = 'USD';
  String _targetCurrency = 'EUR';
  String _amountText = '1000';
  double _amount = 1000.0;
  String? _amountError;
  TransferSpeed _speed = TransferSpeed.instant;
  String _selectedRecipientId = 'rec-maya';
  bool _isSubmitting = false;

  bool _rateAlertEnabled = true;
  double _rateAlertDeltaPercent = 1.0;

  bool _cardFrozen = false;
  bool _contactlessEnabled = true;
  bool _onlinePaymentsEnabled = true;
  bool _showCardDetails = false;
  double _monthlySpendingLimit = 5000.0;

  int _nextTxSeq = 1043;
  int _nextScheduleSeq = 3;
  int _nextRecipientSeq = 8;

  Map<String, double> get balances =>
      Map<String, double>.unmodifiable(_balances);
  List<Recipient> get recipients => List<Recipient>.unmodifiable(_recipients);
  List<TransferRecord> get transfers =>
      List<TransferRecord>.unmodifiable(_transfers);
  List<ScheduledTransfer> get schedules =>
      List<ScheduledTransfer>.unmodifiable(_schedules);
  List<String> get recentCurrencies =>
      List<String>.unmodifiable(_recentCurrencies);

  bool get isRefreshingFx => _isRefreshingFx;
  bool get isSubmitting => _isSubmitting;

  String get sourceCurrency => _sourceCurrency;
  String get targetCurrency => _targetCurrency;
  CurrencySpec get sourceSpec => TransfersSeedData.currency(_sourceCurrency);
  CurrencySpec get targetSpec => TransfersSeedData.currency(_targetCurrency);

  String get amountText => _amountText;
  double get amount => _amount;
  String? get amountError => _amountError;
  bool get canProceed => _amountError == null && _amount > 0 && !_isSubmitting;

  TransferSpeed get speed => _speed;

  bool get rateAlertEnabled => _rateAlertEnabled;
  double get rateAlertDeltaPercent => _rateAlertDeltaPercent;

  bool get cardFrozen => _cardFrozen;
  bool get contactlessEnabled => _contactlessEnabled;
  bool get onlinePaymentsEnabled => _onlinePaymentsEnabled;
  bool get showCardDetails => _showCardDetails;
  double get monthlySpendingLimit => _monthlySpendingLimit;

  Recipient get selectedRecipient => _recipients.firstWhere(
    (Recipient r) => r.id == _selectedRecipientId,
    orElse: () => _recipients.first,
  );

  double balanceOf(String code) => _balances[code] ?? 0.0;

  /// Aggregate wallet value converted to USD.
  double get totalBalanceUsd {
    double total = 0.0;
    for (final MapEntry<String, double> entry in _balances.entries) {
      final CurrencySpec spec = TransfersSeedData.currency(entry.key);
      total += entry.value / spec.ratePerUsd;
    }
    return total.clamp(0.0, _maxSafeCounterValue);
  }

  /// Live mid-market exchange rate between [from] and [to].
  double rateBetween(String from, String to) {
    if (from == to) {
      return 1.0;
    }
    final CurrencySpec fromSpec = TransfersSeedData.currency(from);
    final CurrencySpec toSpec = TransfersSeedData.currency(to);
    final double base = toSpec.ratePerUsd / fromSpec.ratePerUsd;
    return base * _fxMultiplier;
  }

  double get currentRate => rateBetween(_sourceCurrency, _targetCurrency);

  /// Computes a 20-point 30-day FX history ending at [currentRate].
  List<double> sparklinePoints(String from, String to) {
    final CurrencySpec fromSpec = TransfersSeedData.currency(from);
    final CurrencySpec toSpec = TransfersSeedData.currency(to);
    final double live = rateBetween(from, to);
    final int len = math.min(
      fromSpec.relativeSeries30d.length,
      toSpec.relativeSeries30d.length,
    );
    return List<double>.generate(len, (int i) {
      final double rel =
          toSpec.relativeSeries30d[i] / fromSpec.relativeSeries30d[i];
      return live * rel;
    }, growable: false);
  }

  /// Fee charged in [sourceCurrency] for the current amount and rail speed.
  double get feeAmount {
    if (_amountError != null || _amount <= 0 || !_amount.isFinite) {
      return 0.0;
    }
    final double flatInSource = _speed.flatFeeUsd * sourceSpec.ratePerUsd;
    final double raw = (_amount * _speed.feePercent) + flatInSource;
    return math.min(raw, _amount * 0.25).clamp(0.0, _maxSafeCounterValue);
  }

  /// Net converted payout received by the recipient in [targetCurrency].
  double get recipientReceives {
    if (_amountError != null || _amount <= 0 || !_amount.isFinite) {
      return 0.0;
    }
    final double netSource = math.max(0.0, _amount - feeAmount);
    final double converted = netSource * currentRate;
    if (!converted.isFinite) {
      return 0.0;
    }
    return converted.clamp(0.0, _maxSafeCounterValue);
  }

  /// Parses and validates raw numeric input strictly without letting NaN,
  /// Infinity, or extreme magnitudes crash rolling counters.
  void setAmountText(String raw) {
    _amountText = raw;
    final String cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) {
      _amount = 0.0;
      _amountError = 'Enter an amount to send';
      notifyListeners();
      return;
    }
    final double? parsed = double.tryParse(cleaned);
    if (parsed == null || !parsed.isFinite) {
      _amount = 0.0;
      _amountError = 'Enter a valid numeric amount';
      notifyListeners();
      return;
    }
    if (parsed <= 0) {
      _amount = 0.0;
      _amountError = 'Enter an amount greater than 0';
      notifyListeners();
      return;
    }
    if (parsed > maxTransferAmount) {
      _amount = 0.0;
      _amountError = 'Maximum transfer is 1,000,000,000,000';
      notifyListeners();
      return;
    }
    _amount = parsed;
    _amountError = null;
    notifyListeners();
  }

  void setSourceCurrency(String code) {
    if (code == _sourceCurrency) {
      return;
    }
    if (code == _targetCurrency) {
      swapCurrencies();
      return;
    }
    _sourceCurrency = code;
    _recordRecentCurrency(code);
    notifyListeners();
  }

  void setTargetCurrency(String code) {
    if (code == _targetCurrency) {
      return;
    }
    if (code == _sourceCurrency) {
      swapCurrencies();
      return;
    }
    _targetCurrency = code;
    _recordRecentCurrency(code);
    _syncRecipientToCurrency(code);
    notifyListeners();
  }

  void swapCurrencies() {
    final String prevSource = _sourceCurrency;
    _sourceCurrency = _targetCurrency;
    _targetCurrency = prevSource;
    _syncRecipientToCurrency(_targetCurrency);
    notifyListeners();
  }

  void selectRecipient(Recipient recipient) {
    _selectedRecipientId = recipient.id;
    if (recipient.currencyCode != _targetCurrency) {
      if (recipient.currencyCode == _sourceCurrency) {
        _sourceCurrency = _targetCurrency;
      }
      _targetCurrency = recipient.currencyCode;
      _recordRecentCurrency(recipient.currencyCode);
    }
    notifyListeners();
  }

  void setSpeed(TransferSpeed speed) {
    if (_speed == speed) {
      return;
    }
    _speed = speed;
    notifyListeners();
  }

  bool _disposed = false;

  /// Triggers a 750ms shimmer refresh and nudges mid-market FX by ±0.4%.
  void refreshFx() {
    if (_disposed) return;
    _fxTimer?.cancel();
    _isRefreshingFx = true;
    notifyListeners();

    _fxTimer = Timer(const Duration(milliseconds: 750), () {
      if (_disposed) return;
      _fxTick++;
      final double nudge = _fxTick.isOdd ? 1.004 : 0.996;
      _fxMultiplier = (_fxMultiplier * nudge).clamp(0.96, 1.04);
      _isRefreshingFx = false;
      notifyListeners();
    });
  }

  /// Pre-fills calculator and recipient state from an existing transfer.
  void loadRepeatTransfer(TransferRecord record) {
    _sourceCurrency = record.sourceCurrency;
    _targetCurrency = record.targetCurrency;
    final int dec = TransfersSeedData.currency(record.sourceCurrency).decimals;
    final String text = dec == 0
        ? record.sourceAmount.round().toString()
        : record.sourceAmount.toStringAsFixed(
            record.sourceAmount.truncateToDouble() == record.sourceAmount
                ? 0
                : dec,
          );
    setAmountText(text);
    final Recipient match = _recipients.firstWhere(
      (Recipient r) =>
          r.name == record.counterparty &&
          r.currencyCode == record.targetCurrency,
      orElse: () => _recipientForCurrency(record.targetCurrency),
    );
    _selectedRecipientId = match.id;
    notifyListeners();
  }

  /// Executes an authorized transfer with an in-flight submission lock.
  Future<TransferRecord> submitTransfer({required String pin}) async {
    if (_isSubmitting) {
      throw StateError('A transfer is already in progress.');
    }
    if (!canProceed) {
      throw StateError(_amountError ?? 'Enter a valid transfer amount.');
    }
    if (pin.length < 4) {
      throw StateError('Enter your 4-digit security PIN.');
    }
    _isSubmitting = true;
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 520));
      final Recipient recipient = selectedRecipient;
      final double paid = _amount;
      final double received = recipientReceives;
      final double fee = feeAmount;
      final double rate = currentRate;
      final int seq = _nextTxSeq++;

      final TransferRecord record = TransferRecord(
        id: 'tx-$seq',
        referenceCode: 'OR-${948200 + seq}',
        kind: TransferKind.sent,
        counterparty: recipient.name,
        category: 'General',
        sourceCurrency: _sourceCurrency,
        targetCurrency: _targetCurrency,
        sourceAmount: paid,
        targetAmount: received,
        feeAmount: fee,
        exchangeRate: rate,
        rail: _speed.label,
        dateLabel: 'Just now',
        completedSteps: 4,
        timeline: <TransferTimelineEvent>[
          const TransferTimelineEvent(
            timestamp: 'Just now',
            title: 'You set up your transfer',
          ),
          TransferTimelineEvent(
            timestamp: 'Just now',
            title: 'We received your $_sourceCurrency',
          ),
          TransferTimelineEvent(
            timestamp: 'Just now',
            title: 'We paid out your $_targetCurrency',
          ),
          TransferTimelineEvent(
            timestamp: 'Just now',
            title: "Transfer sent to ${recipient.name}'s bank",
            note: 'Delivered via ${_speed.label} (${recipient.bankName}).',
          ),
        ],
      );
      if (!_disposed) {
        final double prevBalance = _balances[_sourceCurrency] ?? 0.0;
        _balances[_sourceCurrency] = math.max(0.0, prevBalance - paid);
        _transfers.insert(0, record);
      }
      return record;
    } finally {
      _isSubmitting = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  (TransferRecord, int)? archiveTransfer(String id) {
    final int idx = _transfers.indexWhere((TransferRecord t) => t.id == id);
    if (idx < 0) {
      return null;
    }
    final TransferRecord removed = _transfers.removeAt(idx);
    notifyListeners();
    return (removed, idx);
  }

  void restoreTransfer(TransferRecord record, int index) {
    if (_transfers.any((TransferRecord t) => t.id == record.id)) {
      return;
    }
    final int safeIndex = index.clamp(0, _transfers.length);
    _transfers.insert(safeIndex, record);
    notifyListeners();
  }

  void addRecipient({
    required String name,
    required String currencyCode,
    required String bankName,
  }) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final List<String> parts = trimmed.split(RegExp(r'\s+'));
    final String initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : trimmed.substring(0, math.min(2, trimmed.length)).toUpperCase();
    final int seq = _nextRecipientSeq++;
    final CurrencySpec spec = TransfersSeedData.currency(currencyCode);
    _recipients.insert(
      0,
      Recipient(
        id: 'rec-$seq',
        name: trimmed,
        initials: initials,
        currencyCode: currencyCode,
        bankName: bankName.trim().isEmpty ? 'Local Bank' : bankName.trim(),
        accountEnding: '${4100 + seq}',
        accountType: 'Personal checking',
        routingLabel: 'Bank code',
        routingNumber: 'ORION$seq',
        accountNumber: '009482${4100 + seq}',
        country: spec.countryLabel,
      ),
    );
    notifyListeners();
  }

  void updateRateAlert({bool? enabled, double? deltaPercent}) {
    if (enabled != null) {
      _rateAlertEnabled = enabled;
    }
    if (deltaPercent != null) {
      _rateAlertDeltaPercent = deltaPercent.clamp(0.5, 3.0);
    }
    notifyListeners();
  }

  void setCardFrozen(bool frozen) {
    if (_cardFrozen == frozen) return;
    _cardFrozen = frozen;
    notifyListeners();
  }

  void setContactlessEnabled(bool enabled) {
    if (_contactlessEnabled == enabled) return;
    _contactlessEnabled = enabled;
    notifyListeners();
  }

  void setOnlinePaymentsEnabled(bool enabled) {
    if (_onlinePaymentsEnabled == enabled) return;
    _onlinePaymentsEnabled = enabled;
    notifyListeners();
  }

  void toggleCardDetails() {
    _showCardDetails = !_showCardDetails;
    notifyListeners();
  }

  void setMonthlySpendingLimit(double limit) {
    _monthlySpendingLimit = limit.clamp(500.0, 25000.0);
    notifyListeners();
  }

  ScheduledTransfer addSchedule({
    required String frequency,
    required String dayLabel,
    required String currencyCode,
    required bool pauseOnLowBalance,
  }) {
    final Recipient recipient = _recipientForCurrency(currencyCode);
    final ScheduledTransfer schedule = ScheduledTransfer(
      id: 'sch-${_nextScheduleSeq++}',
      recipientId: recipient.id,
      recipientName: recipient.name,
      frequency: frequency,
      dayLabel: dayLabel,
      currencyCode: currencyCode,
      amount: (_amountError == null && _amount > 0) ? _amount : 250.0,
      pauseOnLowBalance: pauseOnLowBalance,
    );
    _schedules.insert(0, schedule);
    notifyListeners();
    return schedule;
  }

  (ScheduledTransfer, int)? removeSchedule(String id) {
    final int idx = _schedules.indexWhere((ScheduledTransfer s) => s.id == id);
    if (idx < 0) return null;
    final ScheduledTransfer removed = _schedules.removeAt(idx);
    notifyListeners();
    return (removed, idx);
  }

  void restoreSchedule(ScheduledTransfer schedule, int index) {
    if (_schedules.any((ScheduledTransfer s) => s.id == schedule.id)) {
      return;
    }
    final int safeIndex = index.clamp(0, _schedules.length);
    _schedules.insert(safeIndex, schedule);
    notifyListeners();
  }

  void _recordRecentCurrency(String code) {
    _recentCurrencies
      ..remove(code)
      ..insert(0, code);
    if (_recentCurrencies.length > 4) {
      _recentCurrencies.removeLast();
    }
  }

  void _syncRecipientToCurrency(String code) {
    final Recipient match = _recipientForCurrency(code);
    _selectedRecipientId = match.id;
  }

  Recipient _recipientForCurrency(String code) {
    return _recipients.firstWhere(
      (Recipient r) => r.currencyCode == code,
      orElse: () => _recipients.first,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _fxTimer?.cancel();
    _fxTimer = null;
    super.dispose();
  }
}
