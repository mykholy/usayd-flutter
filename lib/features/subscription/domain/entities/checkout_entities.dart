import '../../../../core/contracts/api_contract.dart';

/// The times of a plan kept for the learner while they review the price
/// (USYD-776). The server decides how long: the app only reads [expiresAtUtc].
class SeriesHold {
  const SeriesHold({
    required this.id,
    required this.expiresAtUtc,
    required this.held,
    this.taken = const [],
  });

  final String id;
  final DateTime expiresAtUtc;

  /// Start instants that are kept.
  final List<DateTime> held;

  /// Start instants somebody else took meanwhile (partial hold).
  final List<DateTime> taken;

  bool get isPartial => taken.isNotEmpty;
}

/// What the learner is asked to pay, exactly as the server computed it
/// (USYD-411). The app does no money maths: it formats these numbers.
class CheckoutQuote {
  const CheckoutQuote({
    required this.id,
    required this.holdId,
    required this.merchant,
    required this.currency,
    required this.subtotalMinor,
    required this.taxMinor,
    required this.totalMinor,
    required this.expiresAtUtc,
    required this.renewalExplain,
    required this.terms,
    required this.refundSummary,
    this.exponent = 2,
    this.discountMinor,
    this.taxIncluded = true,
    this.autoRenews = true,
  });

  final String id;
  final String holdId;

  /// The merchant of record for the learner's market.
  final LocalizedText merchant;
  final String currency;
  final int exponent;
  final int subtotalMinor;
  final int? discountMinor;
  final int taxMinor;
  final int totalMinor;

  /// True when [taxMinor] is already part of [totalMinor].
  final bool taxIncluded;
  final DateTime expiresAtUtc;

  /// This plan renews by itself, so the learner agrees to that too.
  final bool autoRenews;
  final LocalizedText renewalExplain;
  final LocalizedText terms;
  final LocalizedText refundSummary;
}
