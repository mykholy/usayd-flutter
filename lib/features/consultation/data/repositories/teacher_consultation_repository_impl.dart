import 'package:usayd_flutter/core/network/failure_mapper.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_request.dart';
import 'package:usayd_flutter/features/consultation/domain/repositories/teacher_consultation_repository.dart';
import '../datasources/teacher_consultation_remote_data_source.dart';

/// TeacherConsultationRepository backed by its remote data source.
class TeacherConsultationRepositoryImpl
    implements TeacherConsultationRepository {
  const TeacherConsultationRepositoryImpl(this._remote);

  final TeacherConsultationRemoteDataSource _remote;

  @override
  Future<List<ConsultationRequest>> requests() =>
      guardFailure(_remote.requests);

  @override
  Future<void> accept({required String id, required String idempotencyKey}) =>
      guardFailure(
        () => _remote.accept(id: id, idempotencyKey: idempotencyKey),
      );

  @override
  Future<void> decline({required String id, required String idempotencyKey}) =>
      guardFailure(
        () => _remote.decline(id: id, idempotencyKey: idempotencyKey),
      );
}
