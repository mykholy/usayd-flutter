import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/features/preferences/domain/repositories/preferences_repository.dart';

/// Use case over [PreferencesRepository.getPreferences].
class GetPreferencesUseCase implements UseCase<Preference, NoParams> {
  const GetPreferencesUseCase(this._repository);

  final PreferencesRepository _repository;

  @override
  Future<Preference> call(NoParams params) => _repository.getPreferences();
}
