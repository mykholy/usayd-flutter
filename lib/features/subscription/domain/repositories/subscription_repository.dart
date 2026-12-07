import '../../../../core/contracts/api_contract.dart';
import '../entities/schedule_entities.dart';
import '../entities/subscription_entities.dart';

/// Data port for the subscription journey. PROPOSED API (USYD-771): nothing
/// here is approved yet, so production binds a data source that reports
/// `NOT_INTEGRATED`. Throws `Failure`.
abstract interface class SubscriptionRepository {
  /// Plans and their terms from the market's price book.
  @ProposedApi('USYD-771', 'get__v1_subscription_plans')
  Future<PlanCatalog> getCatalog();

  /// “Notify me” while checkout is off, or the country is not served
  /// (USYD-479). Idempotent.
  @ProposedApi('USYD-771', 'post__v1_market_waitlist')
  Future<void> joinWaitlist({String? planId});

  /// The teacher's free times between [fromUtc] and [toUtc], with both
  /// zones (USYD-415, 347, 155). Never invented on the client.
  @ProposedApi('USYD-771', 'get__v1_teachers_id_availability')
  Future<TeacherAvailability> getAvailability({
    required String teacherId,
    required DateTime fromUtc,
    required DateTime toUtc,
  });
}
