import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/features/teacher/domain/entities/teacher_entities.dart';
import 'package:usayd_flutter/features/teacher/domain/repositories/teacher_repository.dart';

/// Parameters for [PublishReportUseCase].
class PublishReportParams {
  const PublishReportParams({
    required this.draft,
    required this.idempotencyKey,
  });

  final ReportDraft draft;
  final String idempotencyKey;
}

/// Builds the approved `LessonReportRequest` from the draft and publishes it.
class PublishReportUseCase implements UseCase<void, PublishReportParams> {
  const PublishReportUseCase(this._repository);

  final TeacherRepository _repository;

  @override
  Future<void> call(PublishReportParams params) {
    final d = params.draft;
    return _repository.postLessonReport(
      d.lessonId,
      LessonReportRequest(
        coveredSegments: [for (final s in d.segments) s.id],
        revisionSegments: [
          for (final s in d.segments)
            if (s.result == SegmentResult.strengthen) s.id,
        ],
        homeworkTasks: const [],
        teacherNotes: d.note,
      ),
      idempotencyKey: params.idempotencyKey,
    );
  }
}
