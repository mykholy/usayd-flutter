import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/features/exam/domain/repositories/exam_repository.dart';

/// Parameters for [SaveExamCheckpointUseCase].
class CheckpointParams {
  const CheckpointParams({
    required this.attemptId,
    required this.attemptVersion,
    required this.answers,
    required this.idempotencyKey,
  });

  final String attemptId;
  final int attemptVersion;
  final List<ExamAnswer> answers;
  final String idempotencyKey;
}

/// Use case over [ExamRepository.postExamCheckpoint].
class SaveExamCheckpointUseCase
    implements UseCase<ExamAttempt, CheckpointParams> {
  const SaveExamCheckpointUseCase(this._repository);

  final ExamRepository _repository;

  @override
  Future<ExamAttempt> call(CheckpointParams params) =>
      _repository.postExamCheckpoint(
        params.attemptId,
        attemptVersion: params.attemptVersion,
        answers: params.answers,
        idempotencyKey: params.idempotencyKey,
      );
}
