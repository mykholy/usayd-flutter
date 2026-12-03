import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/kids/domain/entities/kids_entities.dart';

/// Remote data source for KidsRepository. Errors propagate unmapped; the
/// repository implementation maps them to `Failure`.
abstract interface class KidsRemoteDataSource {
  Future<KidsMissionView> getMission();

  Future<KidsPathView> getPath();

  Future<KidsStarsView> getAchievements();
}

/// Production binding until the approved endpoints and DTO mapping are
/// integrated: every call fails with `NOT_INTEGRATED` (no fabricated data).
class PendingKidsRemoteDataSource implements KidsRemoteDataSource {
  const PendingKidsRemoteDataSource();

  @override
  Future<KidsMissionView> getMission() =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<KidsPathView> getPath() => Future.error(const Failure.notIntegrated());

  @override
  Future<KidsStarsView> getAchievements() =>
      Future.error(const Failure.notIntegrated());
}
