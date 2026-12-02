import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/features/preferences/domain/repositories/preferences_repository.dart';

/// Parameters for [UpdatePreferencesUseCase].
class UpdatePreferencesParams {
  const UpdatePreferencesParams({
    required this.preference,
    required this.idempotencyKey,
  });

  final Preference preference;
  final String idempotencyKey;
}

/// Use case over [PreferencesRepository.patchPreferences].
class UpdatePreferencesUseCase
    implements UseCase<Preference, UpdatePreferencesParams> {
  const UpdatePreferencesUseCase(this._repository);

  final PreferencesRepository _repository;

  @override
  Future<Preference> call(UpdatePreferencesParams params) =>
      _repository.patchPreferences(
        params.preference,
        idempotencyKey: params.idempotencyKey,
      );
}
