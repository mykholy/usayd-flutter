import '../../../core/contracts/api_contract.dart';
import 'assessment_entities.dart';

/// Data port for the free assessment. PROPOSED API: contract 0.23.0 has no
/// assessment operation, so production reports `NOT_INTEGRATED`. Throws
/// `Failure`; `SLOT_TAKEN`, `ASSESSMENT_USED` and `CHECK_FAILED` (the
/// server's anti-bot check) arrive in `Failure.errorMessage`.
abstract interface class AssessmentRepository {
  @ProposedApi('USYD-771', 'get__v1_me_assessment')
  Future<AssessmentStatus> getStatus();

  /// [teacherId] narrows to one teacher, from their profile.
  @ProposedApi('USYD-415', 'get__v1_assessment_slots')
  Future<List<AssessmentSlot>> getSlots({
    required AssessmentAnswers answers,
    String? teacherId,
  });

  @ProposedApi('USYD-154', 'post__v1_assessment_waitlist')
  Future<void> joinWaitlist(AssessmentAnswers answers);

  /// The same [idempotencyKey] on a retry never books twice.
  @ProposedApi('USYD-150', 'post__assessments')
  Future<AssessmentBooking> book({
    required AssessmentAnswers answers,
    required String slotId,
    required String idempotencyKey,
  });
}
