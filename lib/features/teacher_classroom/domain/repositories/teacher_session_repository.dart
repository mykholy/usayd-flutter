import '../../../../core/contracts/api_contract.dart';
import '../entities/teacher_session.dart';

/// Live lesson of the teacher (USYD-764). Throws `Failure`. Not approved.
abstract interface class TeacherSessionRepository {
  @ProposedApi('USYD-764', 'get__v1_teacher_lessons__lessonId__session')
  Future<TeacherSession> getSession(String lessonId);
}
