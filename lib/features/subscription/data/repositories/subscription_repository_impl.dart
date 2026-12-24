import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/checkout_entities.dart';
import '../../domain/entities/schedule_entities.dart';
import '../../domain/entities/subscription_entities.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../datasources/subscription_remote_data_source.dart';

/// SubscriptionRepository backed by [SubscriptionRemoteDataSource].
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  const SubscriptionRepositoryImpl(this._remote);

  final SubscriptionRemoteDataSource _remote;

  @override
  Future<PlanCatalog> getCatalog() => guardFailure(_remote.getCatalog);

  @override
  Future<void> joinWaitlist({String? planId}) =>
      guardFailure(() => _remote.joinWaitlist(planId: planId));

  @override
  Future<TeacherAvailability> getAvailability({
    required String teacherId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => guardFailure(
    () => _remote.getAvailability(
      teacherId: teacherId,
      fromUtc: fromUtc,
      toUtc: toUtc,
    ),
  );

  @override
  Future<SeriesHold> holdSeries({
    required String planId,
    required PlanTerm term,
    required String teacherId,
    required List<DateTime> startsUtc,
    required String idempotencyKey,
    String? learnerId,
  }) => guardFailure(
    () => _remote.holdSeries(
      planId: planId,
      term: term,
      teacherId: teacherId,
      startsUtc: startsUtc,
      idempotencyKey: idempotencyKey,
      learnerId: learnerId,
    ),
  );

  @override
  Future<void> releaseHold(String holdId) =>
      guardFailure(() => _remote.releaseHold(holdId));

  @override
  Future<CheckoutQuote> requestQuote({
    required String holdId,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.requestQuote(holdId: holdId, idempotencyKey: idempotencyKey),
  );
}
