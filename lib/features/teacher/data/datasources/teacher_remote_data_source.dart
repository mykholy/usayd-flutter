import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/features/teacher/domain/entities/teacher_entities.dart';

/// Remote data source for TeacherRepository. Errors propagate unmapped; the
/// repository implementation maps them to `Failure`.
abstract interface class TeacherRemoteDataSource {
  Future<TeacherDayView> getBookings();

  Future<ReportDraft> loadReport(String lessonId);

  Future<void> saveLocalDraft(ReportDraft draft);

  Future<ReportDraft> saveLessonReportDraft(ReportDraft draft);

  Future<void> postLessonReport(
    String lessonId,
    LessonReportRequest request, {
    required String idempotencyKey,
  });
}

/// Production binding until the approved endpoints and DTO mapping are
/// integrated: every call fails with `NOT_INTEGRATED` (no fabricated data).
class PendingTeacherRemoteDataSource implements TeacherRemoteDataSource {
  const PendingTeacherRemoteDataSource();

  @override
  Future<TeacherDayView> getBookings() =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<ReportDraft> loadReport(String lessonId) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> saveLocalDraft(ReportDraft draft) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<ReportDraft> saveLessonReportDraft(ReportDraft draft) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> postLessonReport(
    String lessonId,
    LessonReportRequest request, {
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());
}
