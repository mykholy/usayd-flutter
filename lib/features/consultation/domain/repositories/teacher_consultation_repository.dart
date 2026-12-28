import '../../../../core/contracts/api_contract.dart';
import '../entities/consultation_request.dart';

/// The teacher's side of consultations. PROPOSED API (USYD-796). Throws
/// `Failure`.
abstract interface class TeacherConsultationRepository {
  /// Paid requests only; a hold that was never paid is not listed.
  @ProposedApi('USYD-796', 'get__v1_teacher_consultations')
  Future<List<ConsultationRequest>> requests();

  @ProposedApi('USYD-796', 'post__v1_teacher_consultations_id_accept')
  Future<void> accept({required String id, required String idempotencyKey});

  @ProposedApi('USYD-796', 'post__v1_teacher_consultations_id_decline')
  Future<void> decline({required String id, required String idempotencyKey});
}
