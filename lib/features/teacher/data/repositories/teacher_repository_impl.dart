import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/core/network/failure_mapper.dart';
import 'package:usayd_flutter/features/teacher/domain/entities/teacher_entities.dart';
import 'package:usayd_flutter/features/teacher/domain/repositories/teacher_repository.dart';

import '../datasources/teacher_remote_data_source.dart';

/// TeacherRepository backed by [TeacherRemoteDataSource].
class TeacherRepositoryImpl implements TeacherRepository {
  const TeacherRepositoryImpl(this._remote);

  final TeacherRemoteDataSource _remote;

  @override
  Future<TeacherDayView> getBookings() =>
      guardFailure(() => _remote.getBookings());

  @override
  Future<ReportDraft> loadReport(String lessonId) =>
      guardFailure(() => _remote.loadReport(lessonId));

  @override
  Future<void> saveLocalDraft(ReportDraft draft) =>
      guardFailure(() => _remote.saveLocalDraft(draft));

  @override
  Future<ReportDraft> saveLessonReportDraft(ReportDraft draft) =>
      guardFailure(() => _remote.saveLessonReportDraft(draft));

  @override
  Future<void> postLessonReport(
    String lessonId,
    LessonReportRequest request, {
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.postLessonReport(
      lessonId,
      request,
      idempotencyKey: idempotencyKey,
    ),
  );
}
