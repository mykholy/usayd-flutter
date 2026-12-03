import 'package:usayd_flutter/core/network/failure_mapper.dart';
import 'package:usayd_flutter/features/kids/domain/entities/kids_entities.dart';
import 'package:usayd_flutter/features/kids/domain/repositories/kids_repository.dart';
import '../datasources/kids_remote_data_source.dart';

/// KidsRepository backed by [KidsRemoteDataSource].
class KidsRepositoryImpl implements KidsRepository {
  const KidsRepositoryImpl(this._remote);

  final KidsRemoteDataSource _remote;

  @override
  Future<KidsMissionView> getMission() =>
      guardFailure(() => _remote.getMission());

  @override
  Future<KidsPathView> getPath() => guardFailure(() => _remote.getPath());

  @override
  Future<KidsStarsView> getAchievements() =>
      guardFailure(() => _remote.getAchievements());
}
