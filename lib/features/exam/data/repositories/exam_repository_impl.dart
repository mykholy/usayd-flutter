import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/core/network/failure_mapper.dart';
import 'package:usayd_flutter/features/exam/domain/entities/exam_entities.dart';
import 'package:usayd_flutter/features/exam/domain/repositories/exam_repository.dart';

import '../datasources/exam_remote_data_source.dart';

/// ExamRepository backed by [ExamRemoteDataSource].
class ExamRepositoryImpl implements ExamRepository {
  const ExamRepositoryImpl(this._remote);

  final ExamRemoteDataSource _remote;

  @override
  Future<ExamView> loadAttempt(String attemptId) =>
      guardFailure(() => _remote.loadAttempt(attemptId));

  @override
  Future<ExamAttempt> postExamCheckpoint(
    String attemptId, {
    required int attemptVersion,
    required List<ExamAnswer> answers,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.postExamCheckpoint(
      attemptId,
      attemptVersion: attemptVersion,
      answers: answers,
      idempotencyKey: idempotencyKey,
    ),
  );

  @override
  Future<ExamAttempt> submit(
    String attemptId, {
    required List<ExamAnswer> answers,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.submit(
      attemptId,
      answers: answers,
      idempotencyKey: idempotencyKey,
    ),
  );
}
