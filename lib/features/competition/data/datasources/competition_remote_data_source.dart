import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/competition/domain/entities/competition_entities.dart';

/// Remote data source for CompetitionRepository. Errors propagate unmapped; the
/// repository implementation maps them to `Failure`.
abstract interface class CompetitionRemoteDataSource {
  Future<CompetitionView> getCompetitions();
}

/// Production binding until the approved endpoints and DTO mapping are
/// integrated: every call fails with `NOT_INTEGRATED` (no fabricated data).
class PendingCompetitionRemoteDataSource
    implements CompetitionRemoteDataSource {
  const PendingCompetitionRemoteDataSource();

  @override
  Future<CompetitionView> getCompetitions() =>
      Future.error(const Failure.notIntegrated());
}
