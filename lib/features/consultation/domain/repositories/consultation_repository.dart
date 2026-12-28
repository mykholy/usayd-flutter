import '../../../../core/contracts/api_contract.dart';
import '../entities/consultation_entities.dart';

/// Data port for fiqh consultations. PROPOSED API (USYD-796): nothing here is
/// approved yet, so production binds a data source that reports
/// `NOT_INTEGRATED`. Throws `Failure`.
abstract interface class ConsultationRepository {
  @ProposedApi('USYD-796', 'get__v1_consultations_teachers')
  Future<ConsultationCatalog> listTeachers();

  @ProposedApi('USYD-796', 'get__v1_consultations_teachers_id_slots')
  Future<List<ConsultationSlot>> listSlots({
    required String teacherId,
    required int minutes,
    required DateTime fromUtc,
    required DateTime toUtc,
  });

  /// Keeps the slot for 10 minutes; fails when someone else took it.
  @ProposedApi('USYD-796', 'post__v1_consultations_holds')
  Future<ConsultationHold> hold({
    required String teacherId,
    required int minutes,
    required DateTime startUtc,
    String? question,
  });

  /// Pays a hold; the teacher is notified once this succeeds.
  @ProposedApi('USYD-796', 'post__v1_consultations_id_pay')
  Future<Consultation> pay(String holdId);

  @ProposedApi('USYD-796', 'get__v1_consultations_mine')
  Future<List<Consultation>> mine();

  /// Cancels the learner's own booking. 409 when it can no longer be.
  @ProposedApi('USYD-796', 'post__v1_consultations_id_cancel')
  Future<void> cancel({
    required String consultationId,
    required String idempotencyKey,
  });
}
