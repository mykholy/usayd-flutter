import '../../../../core/contracts/api_contract.dart';
import 'renewal_entities.dart';
import 'subscription_entities.dart';

/// Where the learner's new subscription is once the server decides
/// (USYD-778). Only the server's confirmed status activates anything.
enum ActivationOutcome {
  /// The payment is confirmed but the lessons are not set up yet.
  processing,

  /// Every held time became a lesson.
  booked,

  /// Some times were lost while confirming: the rest are booked, the credits
  /// for the others are safe.
  partial,

  /// Credits first (D2): no dates yet.
  creditsFirst,
}

/// One lesson the server booked for the new plan.
class BookedLesson {
  const BookedLesson({
    required this.id,
    required this.startUtc,
    required this.teacherName,
    required this.minutes,
  });

  final String id;
  final DateTime startUtc;
  final String teacherName;
  final int minutes;
}

/// The result of a confirmed payment (FR-PAY-002, FR-BOOK-001). Every number,
/// date and list is the server's.
class Activation {
  const Activation({
    required this.outcome,
    this.planName,
    this.term,
    this.renewsUtc,
    this.endsUtc,
    this.autoRenew = true,
    this.creditsAdded = 0,
    this.lessons = const [],
    this.toBook = 0,
    this.paymentId,
    this.bookOffer,
  });

  final ActivationOutcome outcome;
  final LocalizedText? planName;
  final PlanTerm? term;

  /// The renewal date, or null when auto-renew is off.
  final DateTime? renewsUtc;

  /// The end date when auto-renew is off.
  final DateTime? endsUtc;
  final bool autoRenew;
  final int creditsAdded;
  final List<BookedLesson> lessons;

  /// Lessons still to book (partial), or all of them (credits first).
  final int toBook;

  /// The payment behind it, for the receipt.
  final String? paymentId;

  /// What to prefill when the learner books the rest (USYD-771 G5).
  final ResubscribeOffer? bookOffer;
}
