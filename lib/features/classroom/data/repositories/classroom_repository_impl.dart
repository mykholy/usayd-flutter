import 'package:usayd_flutter/core/network/failure_mapper.dart';
import 'package:usayd_flutter/features/classroom/domain/entities/classroom_entities.dart';
import 'package:usayd_flutter/features/classroom/domain/repositories/classroom_repository.dart';
import '../datasources/classroom_remote_data_source.dart';

/// ClassroomRepository backed by [ClassroomRemoteDataSource].
class ClassroomRepositoryImpl implements ClassroomRepository {
  const ClassroomRepositoryImpl(this._remote);

  final ClassroomRemoteDataSource _remote;

  @override
  Future<ClassroomSession> postLessonJoin(
    String lessonId, {
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.postLessonJoin(lessonId, idempotencyKey: idempotencyKey),
  );
}
