import '../../../core/common/models/failure.dart';
import '../../../core/network/failure_mapper.dart';
import '../domain/assessment_entities.dart';
import '../domain/assessment_repository.dart';

abstract interface class AssessmentRemoteDataSource {
  Future<AssessmentStatus> getStatus();

  Future<List<AssessmentSlot>> getSlots({
    required AssessmentAnswers answers,
    String? teacherId,
  });

  Future<void> joinWaitlist(AssessmentAnswers answers);

  Future<AssessmentBooking> book({
    required AssessmentAnswers answers,
    required String slotId,
    required String idempotencyKey,
  });
}

/// Production binding until the endpoints exist (no fabricated data).
class PendingAssessmentRemoteDataSource implements AssessmentRemoteDataSource {
  const PendingAssessmentRemoteDataSource();

  @override
  Future<AssessmentStatus> getStatus() =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<List<AssessmentSlot>> getSlots({
    required AssessmentAnswers answers,
    String? teacherId,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<void> joinWaitlist(AssessmentAnswers answers) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<AssessmentBooking> book({
    required AssessmentAnswers answers,
    required String slotId,
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());
}

class AssessmentRepositoryImpl implements AssessmentRepository {
  const AssessmentRepositoryImpl(this._remote);

  final AssessmentRemoteDataSource _remote;

  @override
  Future<AssessmentStatus> getStatus() => guardFailure(_remote.getStatus);

  @override
  Future<List<AssessmentSlot>> getSlots({
    required AssessmentAnswers answers,
    String? teacherId,
  }) => guardFailure(
    () => _remote.getSlots(answers: answers, teacherId: teacherId),
  );

  @override
  Future<void> joinWaitlist(AssessmentAnswers answers) =>
      guardFailure(() => _remote.joinWaitlist(answers));

  @override
  Future<AssessmentBooking> book({
    required AssessmentAnswers answers,
    required String slotId,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.book(
      answers: answers,
      slotId: slotId,
      idempotencyKey: idempotencyKey,
    ),
  );
}
