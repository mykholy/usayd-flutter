import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/competition/domain/entities/competition_entities.dart';
import 'package:usayd_flutter/features/competition/domain/repositories/competition_repository.dart';

/// Use case over [CompetitionRepository.getCompetitions].
class GetCompetitionsUseCase implements UseCase<CompetitionView, NoParams> {
  const GetCompetitionsUseCase(this._repository);

  final CompetitionRepository _repository;

  @override
  Future<CompetitionView> call(NoParams params) =>
      _repository.getCompetitions();
}
