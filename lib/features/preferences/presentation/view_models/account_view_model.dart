import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/features/preferences/domain/usecases/get_preferences_usecase.dart';

/// UX-MOBILE-011 · get__api_v1_me_preferences.
class AccountViewModel {
  AccountViewModel({required GetPreferencesUseCase getPreferences})
    : _getPreferences = getPreferences;

  final GetPreferencesUseCase _getPreferences;
  bool _isDisposed = false;

  final GenericCubit<Preference?> preferences = GenericCubit(null);

  Future<void> load() =>
      preferences.load(() => _getPreferences(const NoParams()));

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    preferences.close();
  }
}
