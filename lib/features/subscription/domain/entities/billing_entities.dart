import '../../../../core/contracts/api_contract.dart';
import 'subscription_entities.dart';

/// An amount exactly as the server sends it: integer minor units, an ISO 4217
/// code and the exponent. The app formats it; it never adds, splits or
/// converts one (USYD-772).
class Money {
  const Money(this.minor, this.currency, {this.exponent = 2});

  final int minor;
  final String currency;
  final int exponent;
}

/// Where the learner's subscription stands. The server decides which one
/// applies: the app never works out “due soon” or “past due” from dates.
enum BillingStatus {
  none,
  pendingPayment,
  active,
  renewalDueSoon,
  pastDue,
  cancelled,
  expired,
}

/// The status card of “My subscription” (USYD-779). Every field is the
/// server's; a card shows only the ones its state has.
class SubscriptionSummary {
  const SubscriptionSummary({
    required this.status,
    this.planName,
    this.term,
    this.nextChargeUtc,
    this.nextCharge,
    this.autoRenews = false,
    this.priceChange,
    this.issue,
    this.atRisk,
    this.endsAtUtc,
    this.canResubscribe = false,
    this.unusedCreditsNote,
  });

  final BillingStatus status;
  final LocalizedText? planName;
  final PlanTerm? term;

  /// Next renewal date and amount (active, renewal due soon, past due).
  final DateTime? nextChargeUtc;
  final Money? nextCharge;
  final bool autoRenews;

  /// A price change the learner is told about before renewal.
  final LocalizedText? priceChange;

  /// What failed (past due), and what is at risk.
  final LocalizedText? issue;
  final LocalizedText? atRisk;

  /// When a cancelled plan stops, or an expired one ended.
  final DateTime? endsAtUtc;

  /// Whether the server lets the learner subscribe again.
  final bool canResubscribe;

  /// What happens to unused credits, per policy (expired).
  final LocalizedText? unusedCreditsNote;
}

/// Why a credit moved (FR-PAY-008). The server names the reason.
enum CreditReason {
  booked,
  done,
  cancelledInTime,
  lateCancel,
  teacherAbsence,
  expired,
  refund,
  renewal,
}

/// How many lessons of credit sit in each state. Whole lessons, never
/// negative. [expiringSoon] and its date are the server's call.
class CreditBalance {
  const CreditBalance({
    this.available = 0,
    this.reserved = 0,
    this.consumed = 0,
    this.returned = 0,
    this.expired = 0,
    this.expiringSoon = 0,
    this.expiringOnUtc,
  });

  final int available;

  /// Booked on a lesson that has not happened yet.
  final int reserved;
  final int consumed;
  final int returned;
  final int expired;
  final int expiringSoon;
  final DateTime? expiringOnUtc;
}

/// One line of the credit history. [change] is signed: a booking is −1, a
/// refund or a return is +1.
class CreditEntry {
  const CreditEntry({
    required this.id,
    required this.atUtc,
    required this.reason,
    required this.change,
  });

  final String id;
  final DateTime atUtc;
  final CreditReason reason;
  final int change;
}

class CreditWallet {
  const CreditWallet({
    this.balance = const CreditBalance(),
    this.history = const [],
  });

  final CreditBalance balance;

  /// Newest first.
  final List<CreditEntry> history;
}

enum PaymentStatus { succeeded, pending, failed, refunded }

/// One line of what a payment covered (plan, tax, discount), from the quote.
class PaymentLine {
  const PaymentLine({required this.label, required this.amount});

  final LocalizedText label;
  final Money amount;
}

/// A payment (USYD-366, 368). The method is a label the server wrote: there
/// is no card number or last-4 field in the app, by design.
class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.atUtc,
    required this.amount,
    required this.status,
    required this.lines,
    this.methodLabel,
    this.providerReference,
    this.refundEligible = false,
  });

  final String id;
  final DateTime atUtc;
  final Money amount;
  final PaymentStatus status;
  final List<PaymentLine> lines;
  final LocalizedText? methodLabel;
  final String? providerReference;

  /// True only when the server says a refund may be requested (USYD-782).
  final bool refundEligible;
}

enum InvoiceKind { invoice, receipt }

/// An invoice or receipt in the list. It carries no download link: signed
/// links expire, so one is asked for when the learner opens the document.
class InvoiceRecord {
  const InvoiceRecord({
    required this.id,
    required this.number,
    required this.issuedAtUtc,
    required this.amount,
    this.kind = InvoiceKind.invoice,
  });

  final String id;
  final String number;
  final DateTime issuedAtUtc;
  final Money amount;
  final InvoiceKind kind;
}

/// Everything “My subscription” shows, as of [fetchedAtUtc]. Kept in memory
/// for the open screen only, so offline shows the last good view without any
/// money data being written to disk.
class BillingSnapshot {
  const BillingSnapshot({
    required this.summary,
    required this.wallet,
    required this.payments,
    required this.invoices,
    required this.fetchedAtUtc,
  });

  final SubscriptionSummary summary;
  final CreditWallet wallet;
  final List<PaymentRecord> payments;
  final List<InvoiceRecord> invoices;
  final DateTime fetchedAtUtc;
}
