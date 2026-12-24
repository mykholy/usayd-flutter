import '../../../../core/contracts/api_contract.dart';
import '../entities/checkout_entities.dart';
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

  /// Keeps every chosen time for a short while. Some may come back in
  /// `taken` (partial hold). Fails with `SLOT_TAKEN` (409) when none is
  /// free, `PLAN_NOT_SOLD` (422) or `TOO_MANY_ATTEMPTS` (429). The same
  /// [idempotencyKey] on a retry never holds twice.
  /// [learnerId] is the guardian's child the lessons are for (G10); null
  /// means the signed-in learner. The server refuses a child without an
  /// approved consent (403 `CONSENT_REQUIRED`). The quote is bound to the
  /// hold, so it needs no learner of its own.
  @ProposedApi('USYD-771', 'post__v1_subscription_holds')
  Future<SeriesHold> holdSeries({
    required String planId,
    required PlanTerm term,
    required String teacherId,
    required List<DateTime> startsUtc,
    required String idempotencyKey,
    String? learnerId,
  });

  /// Gives the times back (leaving checkout). Best effort: the hold also
  /// expires on its own.
  @ProposedApi('USYD-771', 'delete__v1_subscription_holds_id')
  Future<void> releaseHold(String holdId);

  /// The price of the held plan. Totals and tax are the server's.
  @ProposedApi('USYD-771', 'post__v1_checkout_quotes')
  Future<CheckoutQuote> requestQuote({
    required String holdId,
    required String idempotencyKey,
  });
}
