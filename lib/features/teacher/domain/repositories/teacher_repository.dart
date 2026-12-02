import '../../../../core/contracts/api_contract.dart';
import '../../../../core/contracts/session_models.dart';
import '../entities/teacher_entities.dart';

/// Data port for the teacher app (UX-MOBILE-009/010).
abstract interface class TeacherRepository {
  /// Bookings for the teacher role.
  @OperationId('get_bookings')
  Future<TeacherDayView> getBookings();

  /// Local draft if any, else the empty form for the lesson.
  @ApiGap('Form scaffold (segments) has no approved read operation.')
  Future<ReportDraft> loadReport(String lessonId);

  /// Autosave to this device (encrypted offline storage).
  Future<void> saveLocalDraft(ReportDraft draft);

  /// Server draft with If-Match; 412 → conflict Failure with server fields.
  @ProposedApi('P-35', 'saveLessonReportDraft')
  Future<ReportDraft> saveLessonReportDraft(ReportDraft draft);

  @OperationId('post__lessons__lessonId__report')
  Future<void> postLessonReport(
    String lessonId,
    LessonReportRequest request, {
    required String idempotencyKey,
  });
}
