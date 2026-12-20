import '../../../../core/contracts/api_contract.dart';
import 'billing_entities.dart';

/// Where a refund request is (USYD-782). The server moves it; the app only
/// shows it.
enum RefundStatus { requested, underReview, approved, rejected, paidOut }

/// One reason the server offers for asking for a refund.
class RefundReason {
  const RefundReason({required this.id, required this.label});

  final String id;
  final LocalizedText label;
}

/// What the learner may do about one payment: ask (with these reasons), or
/// why not. Every word and the answer itself are the server's.
class RefundForm {
  const RefundForm({
    required this.paymentId,
    required this.eligible,
    this.reasons = const [],
    this.notEligibleReason,
    this.guardianOnly = false,
  });

  final String paymentId;
  final bool eligible;
  final List<RefundReason> reasons;

  /// For example “outside the refund window”.
  final LocalizedText? notEligibleReason;

  /// True for a child: only the guardian asks (S11).
  final bool guardianOnly;
}

/// What the refund would do, before the learner confirms. The app adds up
/// nothing: the amount, the deduction and the notes are the server's.
class RefundPreview {
  const RefundPreview({
    required this.id,
    required this.amount,
    required this.creditsNote,
    required this.lessonsNote,
    required this.duration,
    this.deduction,
    this.deductionNote,
  });

  final String id;
  final Money amount;
  final Money? deduction;
  final LocalizedText? deductionNote;

  /// What happens to the credits that are left.
  final LocalizedText creditsNote;

  /// What happens to lessons already booked.
  final LocalizedText lessonsNote;

  /// How long it takes.
  final LocalizedText duration;
}

/// A refund request and where it is.
class RefundRequest {
  const RefundRequest({
    required this.id,
    required this.paymentId,
    required this.status,
    required this.requestedUtc,
    this.amount,
    this.rejectionReason,
    this.paidOutUtc,
    this.methodLabel,
  });

  final String id;
  final String paymentId;
  final RefundStatus status;
  final DateTime requestedUtc;
  final Money? amount;
  final LocalizedText? rejectionReason;
  final DateTime? paidOutUtc;
  final LocalizedText? methodLabel;

  /// One open request per payment: until the server settles it, a second
  /// one is not allowed.
  bool get isOpen =>
      status == RefundStatus.requested ||
      status == RefundStatus.underReview ||
      status == RefundStatus.approved;
}
