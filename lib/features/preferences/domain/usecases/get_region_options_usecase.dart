import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/preferences/domain/entities/preferences_entities.dart';
import 'package:usayd_flutter/features/preferences/domain/repositories/preferences_repository.dart';

/// Use case over [PreferencesRepository.getRegionOptions].
class GetRegionOptionsUseCase implements UseCase<RegionOptions, NoParams> {
  const GetRegionOptionsUseCase(this._repository);

  final PreferencesRepository _repository;

  @override
  Future<RegionOptions> call(NoParams params) => _repository.getRegionOptions();
}
