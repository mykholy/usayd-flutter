import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/schedule_entities.dart';

/// Remote data source for ScheduleRepository. Errors propagate unmapped; the
/// repository implementation maps them to `Failure`.
abstract interface class ScheduleRemoteDataSource {
  Future<ScheduleView> getBookings();
}

/// Production binding until the approved endpoints and DTO mapping are
/// integrated: every call fails with `NOT_INTEGRATED` (no fabricated data).
class PendingScheduleRemoteDataSource implements ScheduleRemoteDataSource {
  const PendingScheduleRemoteDataSource();

  @override
  Future<ScheduleView> getBookings() =>
      Future.error(const Failure.notIntegrated());
}
