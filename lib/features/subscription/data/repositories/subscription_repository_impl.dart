import '../../../../core/network/failure_mapper.dart';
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
}
