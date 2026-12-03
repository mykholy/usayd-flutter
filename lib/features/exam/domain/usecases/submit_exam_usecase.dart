import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/features/exam/domain/repositories/exam_repository.dart';

/// Parameters for [SubmitExamUseCase].
class SubmitExamParams {
  const SubmitExamParams({
    required this.attemptId,
    required this.answers,
    required this.idempotencyKey,
  });

  final String attemptId;
  final List<ExamAnswer> answers;
  final String idempotencyKey;
}

/// Use case over [ExamRepository.submit].
class SubmitExamUseCase implements UseCase<ExamAttempt, SubmitExamParams> {
  const SubmitExamUseCase(this._repository);

  final ExamRepository _repository;

  @override
  Future<ExamAttempt> call(SubmitExamParams params) => _repository.submit(
    params.attemptId,
    answers: params.answers,
    idempotencyKey: params.idempotencyKey,
  );
}
