import '../../../../core/contracts/api_contract.dart';
import '../../../../core/contracts/session_models.dart';
import '../entities/classroom_entities.dart';

/// Media adapter for the chosen video vendor (O-03). No SDK in this build.
abstract interface class ClassroomProvider {
  Future<void> connect(JoinResponse join);
  Future<void> setMicrophone({required bool enabled});
  Future<void> setCamera({required bool enabled});
  Future<void> disconnect();
}

/// Data port for the classroom.
abstract interface class ClassroomRepository {
  @OperationId('post__lessons__lessonId__join')
  Future<ClassroomSession> postLessonJoin(
    String lessonId, {
    required String idempotencyKey,
  });
}
