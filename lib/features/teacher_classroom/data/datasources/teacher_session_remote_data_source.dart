import '../../../../core/common/models/failure.dart';
import '../../domain/entities/teacher_session.dart';

/// Remote data source for TeacherSessionRepository (PROPOSED, USYD-764).
abstract interface class TeacherSessionRemoteDataSource {
  Future<TeacherSession> getSession(String lessonId);
}

/// Production binding until the endpoint is approved.
class PendingTeacherSessionRemoteDataSource
    implements TeacherSessionRemoteDataSource {
  const PendingTeacherSessionRemoteDataSource();

  @override
  Future<TeacherSession> getSession(String lessonId) async =>
      throw const Failure('NOT_INTEGRATED');
}
