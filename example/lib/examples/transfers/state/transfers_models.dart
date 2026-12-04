import 'package:flutter/foundation.dart';

/// Direction or nature of a transfer ledger entry.
enum TransferKind { sent, received, converted }

/// Delivery rail speed controlling fee rate and estimated arrival time.
enum TransferSpeed {
  instant(
    label: 'Instant transfer',
    arrivalLabel: 'In seconds',
    detail: 'Priority real-time rail with guaranteed rate lock',
    feePercent: 0.0052,
    flatFeeUsd: 0.90,
  ),
  fast(
    label: 'Fast transfer',
    arrivalLabel: 'In 2 minutes',
    detail: 'Low-cost local network settlement',
    feePercent: 0.0038,
    flatFeeUsd: 0.50,
  ),
  standard(
    label: 'Low-cost transfer',
    arrivalLabel: 'Within 4 hours',
    detail: 'Lowest fee via batched clearing rails',
    feePercent: 0.0024,
    flatFeeUsd: 0.25,
  );

  const TransferSpeed({
    required this.label,
    required this.arrivalLabel,
    required this.detail,
    required this.feePercent,
    required this.flatFeeUsd,
  });

  final String label;
  final String arrivalLabel;
  final String detail;
  final double feePercent;
  final double flatFeeUsd;
}

/// Static specification and 30-day FX trajectory for a supported currency.
@immutable
class CurrencySpec {
  const CurrencySpec({
    required this.code,
    required this.name,
    required this.symbol,
    required this.decimals,
    required this.ratePerUsd,
    required this.relativeSeries30d,
    required this.countryLabel,
  });

  final String code;
  final String name;
  final String symbol;
  final int decimals;

  /// Mid-market units of this currency equal to 1.00 USD.
  final double ratePerUsd;

  /// Normalized 30-day relative movement multipliers ending at `1.0` so any
  /// cross-currency pair computes a smooth directional history.
  final List<double> relativeSeries30d;

  final String countryLabel;

  /// Formats [amount] with thousands grouping and currency precision.
  String format(
    double amount, {
    bool includeCode = true,
    bool includeSymbol = false,
  }) {
    final double safe = amount.isFinite ? amount.abs() : 0.0;
    final String sign = amount.isFinite && amount < 0 ? '-' : '';
    final String formatted = formatGroupedNumber(safe, decimals: decimals);
    final String prefix = includeSymbol ? symbol : '';
    final String suffix = includeCode ? ' $code' : '';
    return '$sign$prefix$formatted$suffix';
  }
}

/// Verified payout recipient with local bank coordinates.
@immutable
class Recipient {
  const Recipient({
    required this.id,
    required this.name,
    required this.initials,
    required this.currencyCode,
    required this.bankName,
    required this.accountEnding,
    required this.accountType,
    required this.routingLabel,
    required this.routingNumber,
    required this.accountNumber,
    required this.country,
  });

  final String id;
  final String name;
  final String initials;
  final String currencyCode;
  final String bankName;
  final String accountEnding;
  final String accountType;
  final String routingLabel;
  final String routingNumber;
  final String accountNumber;
  final String country;

  String get bankHint => '$bankName ending ·· $accountEnding';
}

/// One chronological milestone on a transfer's delivery timeline.
@immutable
class TransferTimelineEvent {
  const TransferTimelineEvent({
    required this.timestamp,
    required this.title,
    this.note,
    this.completed = true,
  });

  final String timestamp;
  final String title;
  final String? note;
  final bool completed;
}

/// Completed or in-flight transfer recorded in the account ledger.
@immutable
class TransferRecord {
  const TransferRecord({
    required this.id,
    required this.referenceCode,
    required this.kind,
    required this.counterparty,
    required this.category,
    required this.sourceCurrency,
    required this.targetCurrency,
    required this.sourceAmount,
    required this.targetAmount,
    required this.feeAmount,
    required this.exchangeRate,
    required this.rail,
    required this.dateLabel,
    required this.completedSteps,
    required this.timeline,
  });

  final String id;
  final String referenceCode;
  final TransferKind kind;
  final String counterparty;
  final String category;
  final String sourceCurrency;
  final String targetCurrency;
  final double sourceAmount;
  final double targetAmount;
  final double feeAmount;
  final double exchangeRate;
  final String rail;
  final String dateLabel;
  final int completedSteps;
  final List<TransferTimelineEvent> timeline;

  String get kindVerb => switch (kind) {
    TransferKind.sent => 'Sent',
    TransferKind.received => 'Received',
    TransferKind.converted => 'Converted',
  };
}

/// Saved recurring transfer rule managed from the Schedule tab.
@immutable
class ScheduledTransfer {
  const ScheduledTransfer({
    required this.id,
    required this.recipientId,
    required this.recipientName,
    required this.frequency,
    required this.dayLabel,
    required this.currencyCode,
    required this.amount,
    required this.pauseOnLowBalance,
  });

  final String id;
  final String recipientId;
  final String recipientName;
  final String frequency;
  final String dayLabel;
  final String currencyCode;
  final double amount;
  final bool pauseOnLowBalance;
}

/// Formats a finite non-negative number with comma thousands separators.
String formatGroupedNumber(double value, {int decimals = 2}) {
  if (!value.isFinite) {
    return '0';
  }
  final String fixed = value.toStringAsFixed(decimals);
  final List<String> parts = fixed.split('.');
  final String intPart = parts[0];
  final StringBuffer grouped = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) {
      grouped.write(',');
    }
    grouped.write(intPart[i]);
  }
  if (parts.length == 2 && decimals > 0) {
    grouped
      ..write('.')
      ..write(parts[1]);
  }
  return grouped.toString();
}
