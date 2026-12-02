import '../../../../core/contracts/api_contract.dart';
import '../entities/today_entities.dart';

/// Data port for Today (UX-MOBILE-002, S02). Throws `Failure`.
abstract interface class TodayRepository {
  /// GET /api/v1/learners/{id}/learning-summary, combined with the next
  /// booking (get_bookings) and the latest suggestion.
  @OperationId('getLearnerLearningSummary')
  Future<TodayView> getLearnerLearningSummary();
}
