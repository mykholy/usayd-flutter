import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_entities.dart';

/// Remote data source for ConsultationRepository (PROPOSED API, USYD-796).
abstract interface class ConsultationRemoteDataSource {
  Future<ConsultationCatalog> listTeachers();

  Future<List<ConsultationSlot>> listSlots({
    required String teacherId,
    required int minutes,
    required DateTime fromUtc,
    required DateTime toUtc,
  });

  Future<ConsultationHold> hold({
    required String teacherId,
    required int minutes,
    required DateTime startUtc,
    String? question,
  });

  Future<Consultation> pay(String holdId);

  Future<List<Consultation>> mine();

  Future<void> cancel({
    required String consultationId,
    required String idempotencyKey,
  });
}

/// Production binding until the approved endpoints exist: every call fails
/// with `NOT_INTEGRATED` (no fabricated data).
class PendingConsultationRemoteDataSource
    implements ConsultationRemoteDataSource {
  const PendingConsultationRemoteDataSource();

  Future<T> _no<T>() => Future.error(const Failure.notIntegrated());

  @override
  Future<ConsultationCatalog> listTeachers() => _no();

  @override
  Future<List<ConsultationSlot>> listSlots({
    required String teacherId,
    required int minutes,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => _no();

  @override
  Future<ConsultationHold> hold({
    required String teacherId,
    required int minutes,
    required DateTime startUtc,
    String? question,
  }) => _no();

  @override
  Future<Consultation> pay(String holdId) => _no();

  @override
  Future<List<Consultation>> mine() => _no();

  @override
  Future<void> cancel({
    required String consultationId,
    required String idempotencyKey,
  }) => _no();
}
