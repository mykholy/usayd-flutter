import '../../../../core/common/models/failure.dart';
import '../../domain/entities/schedule_entities.dart';
import '../../domain/entities/subscription_entities.dart';

/// Remote data source for SubscriptionRepository (PROPOSED API, USYD-771).
abstract interface class SubscriptionRemoteDataSource {
  Future<PlanCatalog> getCatalog();

  Future<void> joinWaitlist({String? planId});

  Future<TeacherAvailability> getAvailability({
    required String teacherId,
    required DateTime fromUtc,
    required DateTime toUtc,
  });
}

/// Production binding until the approved endpoints exist: every call fails
/// with `NOT_INTEGRATED` (no fabricated data).
class PendingSubscriptionRemoteDataSource
    implements SubscriptionRemoteDataSource {
  const PendingSubscriptionRemoteDataSource();

  @override
  Future<PlanCatalog> getCatalog() =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> joinWaitlist({String? planId}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<TeacherAvailability> getAvailability({
    required String teacherId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => Future.error(const Failure.notIntegrated());
}
