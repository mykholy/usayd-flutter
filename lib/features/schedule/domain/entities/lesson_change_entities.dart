import '../../../../core/contracts/api_contract.dart';

/// What happens to the learner's credit when a lesson is cancelled. The
/// server decides (O-02, USYD-770 D13); the app only shows it.
enum CreditOutcome { returned, used }

/// What the server says about one booked lesson: which changes are open and
/// anything pending. The app never works eligibility out from dates.
class LessonManage {
  const LessonManage({
    required this.bookingId,
    this.canCancel = false,
    this.canReschedule = false,
    this.request,
    this.makeupOfferId,
    this.outcomeNote,
  });

  final String bookingId;
  final bool canCancel;
  final bool canReschedule;

  /// A reschedule request that is waiting for, or has had, an answer.
  final RescheduleRequest? request;

  /// A makeup lesson on offer for this lesson (teacher absence or platform
  /// cancel).
  final String? makeupOfferId;

  /// “What happened” for a no-show or an absence, only displayed.
  final LocalizedText? outcomeNote;
}

/// The life of a reschedule request the teacher must approve (USYD-416).
enum RescheduleRequestStatus { pending, approved, declined, expired }

class RescheduleRequest {
  const RescheduleRequest({
    required this.id,
    required this.status,
    required this.requestedStartUtc,
    this.alternatives = const [],
  });

  final String id;
  final RescheduleRequestStatus status;
  final DateTime requestedStartUtc;

  /// Times the teacher offers instead (declined).
  final List<DateTime> alternatives;
}

/// The server's answer to “what if I cancel?”. The learner confirms this
/// exact outcome; [id] goes back with the confirmation.
class CancelPreview {
  const CancelPreview({required this.id, required this.outcome, this.explain});

  final String id;
  final CreditOutcome outcome;
  final LocalizedText? explain;
}

class CancelResult {
  const CancelResult({required this.outcome});

  final CreditOutcome outcome;
}

/// Free times for a new slot with the same teacher, in both zones, and
/// whether the teacher must approve (a request) or it is confirmed at once.
class SlotOptions {
  const SlotOptions({
    required this.learnerZoneId,
    required this.teacherZoneId,
    required this.slots,
    this.needsApproval = false,
    this.note,
  });

  final String learnerZoneId;
  final String teacherZoneId;

  /// Start instants, UTC.
  final List<DateTime> slots;
  final bool needsApproval;

  /// The outcome the server explains before the learner confirms.
  final LocalizedText? note;
}

/// A reschedule either took effect, or became a request.
class RescheduleResult {
  const RescheduleResult({this.newStartUtc, this.request});

  /// Set when the change is confirmed.
  final DateTime? newStartUtc;

  /// Set when the teacher has to approve.
  final RescheduleRequest? request;

  bool get confirmed => request == null;
}

/// A makeup lesson offered after a teacher absence or a platform cancel. The
/// credit was already returned; the learner picks a slot or keeps it.
class MakeupOffer {
  const MakeupOffer({
    required this.id,
    required this.originalStartUtc,
    required this.expiresAtUtc,
    required this.learnerZoneId,
    required this.teacherZoneId,
    required this.slots,
  });

  final String id;
  final DateTime originalStartUtc;
  final DateTime expiresAtUtc;
  final String learnerZoneId;
  final String teacherZoneId;
  final List<DateTime> slots;
}

/// Credits for extra lessons (FR-PAY-008). Whole lessons. The flags are the
/// server's (USYD-770 D4 top-up, D5 change plan).
class CreditsLeft {
  const CreditsLeft({
    required this.available,
    this.nextRenewalUtc,
    this.canTopUp = false,
    this.canChangePlan = false,
  });

  final int available;
  final DateTime? nextRenewalUtc;
  final bool canTopUp;
  final bool canChangePlan;
}
