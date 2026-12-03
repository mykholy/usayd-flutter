import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/classroom/domain/entities/classroom_entities.dart';
import 'package:usayd_flutter/features/classroom/domain/repositories/classroom_repository.dart';

/// Parameters for [JoinLessonUseCase].
class JoinLessonParams {
  const JoinLessonParams({
    required this.lessonId,
    required this.idempotencyKey,
  });

  final String lessonId;
  final String idempotencyKey;
}

/// Use case over [ClassroomRepository.postLessonJoin].
class JoinLessonUseCase implements UseCase<ClassroomSession, JoinLessonParams> {
  const JoinLessonUseCase(this._repository);

  final ClassroomRepository _repository;

  @override
  Future<ClassroomSession> call(JoinLessonParams params) => _repository
      .postLessonJoin(params.lessonId, idempotencyKey: params.idempotencyKey);
}
