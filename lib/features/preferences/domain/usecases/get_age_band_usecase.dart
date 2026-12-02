import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/preferences/domain/entities/preferences_entities.dart';
import 'package:usayd_flutter/features/preferences/domain/repositories/preferences_repository.dart';

/// Use case over [PreferencesRepository.getAgeBand].
class GetAgeBandUseCase implements UseCase<AgeBand, NoParams> {
  const GetAgeBandUseCase(this._repository);

  final PreferencesRepository _repository;

  @override
  Future<AgeBand> call(NoParams params) => _repository.getAgeBand();
}
