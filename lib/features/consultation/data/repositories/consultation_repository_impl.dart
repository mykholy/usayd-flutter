import 'package:usayd_flutter/core/network/failure_mapper.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_entities.dart';
import 'package:usayd_flutter/features/consultation/domain/repositories/consultation_repository.dart';
import '../datasources/consultation_remote_data_source.dart';

/// ConsultationRepository backed by [ConsultationRemoteDataSource].
class ConsultationRepositoryImpl implements ConsultationRepository {
  const ConsultationRepositoryImpl(this._remote);

  final ConsultationRemoteDataSource _remote;

  @override
  Future<ConsultationCatalog> listTeachers() =>
      guardFailure(_remote.listTeachers);

  @override
  Future<List<ConsultationSlot>> listSlots({
    required String teacherId,
    required int minutes,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => guardFailure(
    () => _remote.listSlots(
      teacherId: teacherId,
      minutes: minutes,
      fromUtc: fromUtc,
      toUtc: toUtc,
    ),
  );

  @override
  Future<ConsultationHold> hold({
    required String teacherId,
    required int minutes,
    required DateTime startUtc,
    String? question,
  }) => guardFailure(
    () => _remote.hold(
      teacherId: teacherId,
      minutes: minutes,
      startUtc: startUtc,
      question: question,
    ),
  );

  @override
  Future<Consultation> pay(String holdId) =>
      guardFailure(() => _remote.pay(holdId));

  @override
  Future<List<Consultation>> mine() => guardFailure(_remote.mine);

  @override
  Future<void> cancel({
    required String consultationId,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.cancel(
      consultationId: consultationId,
      idempotencyKey: idempotencyKey,
    ),
  );
}
