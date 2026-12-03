import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/features/exam/domain/entities/exam_entities.dart';

/// Remote data source for ExamRepository. Errors propagate unmapped; the
/// repository implementation maps them to `Failure`.
abstract interface class ExamRemoteDataSource {
  Future<ExamView> loadAttempt(String attemptId);

  Future<ExamAttempt> postExamCheckpoint(
    String attemptId, {
    required int attemptVersion,
    required List<ExamAnswer> answers,
    required String idempotencyKey,
  });

  Future<ExamAttempt> submit(
    String attemptId, {
    required List<ExamAnswer> answers,
    required String idempotencyKey,
  });
}

/// Production binding until the approved endpoints and DTO mapping are
/// integrated: every call fails with `NOT_INTEGRATED` (no fabricated data).
class PendingExamRemoteDataSource implements ExamRemoteDataSource {
  const PendingExamRemoteDataSource();

  @override
  Future<ExamView> loadAttempt(String attemptId) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<ExamAttempt> postExamCheckpoint(
    String attemptId, {
    required int attemptVersion,
    required List<ExamAnswer> answers,
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<ExamAttempt> submit(
    String attemptId, {
    required List<ExamAnswer> answers,
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());
}
