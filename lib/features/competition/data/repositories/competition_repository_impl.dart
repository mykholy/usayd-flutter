import 'package:usayd_flutter/core/network/failure_mapper.dart';
import 'package:usayd_flutter/features/competition/domain/entities/competition_entities.dart';
import 'package:usayd_flutter/features/competition/domain/repositories/competition_repository.dart';
import '../datasources/competition_remote_data_source.dart';

/// CompetitionRepository backed by [CompetitionRemoteDataSource].
class CompetitionRepositoryImpl implements CompetitionRepository {
  const CompetitionRepositoryImpl(this._remote);

  final CompetitionRemoteDataSource _remote;

  @override
  Future<CompetitionView> getCompetitions() =>
      guardFailure(() => _remote.getCompetitions());
}
