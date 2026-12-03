import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/classroom/domain/entities/classroom_entities.dart';

/// Remote data source for ClassroomRepository. Errors propagate unmapped; the
/// repository implementation maps them to `Failure`.
abstract interface class ClassroomRemoteDataSource {
  Future<ClassroomSession> postLessonJoin(
    String lessonId, {
    required String idempotencyKey,
  });
}

/// Production binding until the approved endpoints and DTO mapping are
/// integrated: every call fails with `NOT_INTEGRATED` (no fabricated data).
class PendingClassroomRemoteDataSource implements ClassroomRemoteDataSource {
  const PendingClassroomRemoteDataSource();

  @override
  Future<ClassroomSession> postLessonJoin(
    String lessonId, {
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());
}
