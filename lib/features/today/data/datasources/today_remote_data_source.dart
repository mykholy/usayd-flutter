import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/today/domain/entities/today_entities.dart';

/// Remote data source for TodayRepository. Errors propagate unmapped; the
/// repository implementation maps them to `Failure`.
abstract interface class TodayRemoteDataSource {
  Future<TodayView> getLearnerLearningSummary();
}

/// Production binding until the approved endpoints and DTO mapping are
/// integrated: every call fails with `NOT_INTEGRATED` (no fabricated data).
class PendingTodayRemoteDataSource implements TodayRemoteDataSource {
  const PendingTodayRemoteDataSource();

  @override
  Future<TodayView> getLearnerLearningSummary() =>
      Future.error(const Failure.notIntegrated());
}
