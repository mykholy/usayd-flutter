import '../../../../core/contracts/api_contract.dart';
import '../../../../core/contracts/session_models.dart';
import '../entities/exam_entities.dart';

/// Data port for an exam attempt. Checkpoints are sent on every change with
/// the attempt version; offline checkpoints go to the encrypted queue (J13).
abstract interface class ExamRepository {
  @ApiGap('Question payload has no approved read operation.')
  Future<ExamView> loadAttempt(String attemptId);

  @OperationId('postExamCheckpoint')
  Future<ExamAttempt> postExamCheckpoint(
    String attemptId, {
    required int attemptVersion,
    required List<ExamAnswer> answers,
    required String idempotencyKey,
  });

  @OperationId('post__exam_attempts__attemptId__submit')
  Future<ExamAttempt> submit(
    String attemptId, {
    required List<ExamAnswer> answers,
    required String idempotencyKey,
  });
}
