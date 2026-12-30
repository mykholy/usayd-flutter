import '../../domain/entities/teacher_session.dart';
import '../../domain/repositories/teacher_session_repository.dart';
import '../datasources/teacher_session_remote_data_source.dart';

class TeacherSessionRepositoryImpl implements TeacherSessionRepository {
  const TeacherSessionRepositoryImpl(this._remote);

  final TeacherSessionRemoteDataSource _remote;

  @override
  Future<TeacherSession> getSession(String lessonId) =>
      _remote.getSession(lessonId);
}
