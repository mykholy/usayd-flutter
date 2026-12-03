import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/ai_coach/domain/entities/coach_entities.dart';

/// Remote data source for CoachRepository. Errors propagate unmapped; the
/// repository implementation maps them to `Failure`.
abstract interface class CoachRemoteDataSource {
  Future<CoachView> postLearningPlansSuggestions();
}

/// Production binding until the approved endpoints and DTO mapping are
/// integrated: every call fails with `NOT_INTEGRATED` (no fabricated data).
class PendingCoachRemoteDataSource implements CoachRemoteDataSource {
  const PendingCoachRemoteDataSource();

  @override
  Future<CoachView> postLearningPlansSuggestions() =>
      Future.error(const Failure.notIntegrated());
}
