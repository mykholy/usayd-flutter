import '../../../../core/contracts/api_contract.dart';
import '../entities/revision_entities.dart';

/// Today's revision (USYD-762, UX-LEARNER-014). Throws `Failure`. Not
/// approved yet. The server updates the memory map from what is sent.
abstract interface class RevisionRepository {
  @ProposedApi('USYD-354', 'get__v1_me_revision_tasks')
  Future<List<RevisionTask>> getTasks();

  /// The same [idempotencyKey] on a retry records the task once.
  @ProposedApi('USYD-355', 'post__v1_me_revision_tasks_id_evidence')
  Future<void> complete({
    required String taskId,
    required SelfCheck rating,
    required String idempotencyKey,
  });
}
