import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_request.dart';

/// Remote data source for TeacherConsultationRepository (PROPOSED API,
/// USYD-796).
abstract interface class TeacherConsultationRemoteDataSource {
  Future<List<ConsultationRequest>> requests();

  Future<void> accept({required String id, required String idempotencyKey});

  Future<void> decline({required String id, required String idempotencyKey});
}

/// Production binding until the approved endpoints exist.
class PendingTeacherConsultationRemoteDataSource
    implements TeacherConsultationRemoteDataSource {
  const PendingTeacherConsultationRemoteDataSource();

  Future<T> _no<T>() => Future.error(const Failure.notIntegrated());

  @override
  Future<List<ConsultationRequest>> requests() => _no();

  @override
  Future<void> accept({required String id, required String idempotencyKey}) =>
      _no();

  @override
  Future<void> decline({required String id, required String idempotencyKey}) =>
      _no();
}
