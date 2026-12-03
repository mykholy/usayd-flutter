import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/features/preferences/domain/entities/preferences_entities.dart';
import 'package:usayd_flutter/features/preferences/domain/usecases/get_region_options_usecase.dart';
import 'package:usayd_flutter/features/preferences/domain/usecases/update_preferences_usecase.dart';

/// Region & language selection.
class RegionSelection {
  const RegionSelection({
    required this.locale,
    required this.country,
    required this.zoneId,
  });

  final String locale;
  final String country;
  final String zoneId;

  RegionSelection copyWith({String? locale, String? country, String? zoneId}) =>
      RegionSelection(
        locale: locale ?? this.locale,
        country: country ?? this.country,
        zoneId: zoneId ?? this.zoneId,
      );
}

/// UX-GLOB-017 · patch__api_v1_me_preferences. Each setting is independent:
/// changing language never changes prices, currency or lesson times.
class RegionViewModel {
  RegionViewModel({
    required GetRegionOptionsUseCase getOptions,
    required UpdatePreferencesUseCase updatePreferences,
  }) : _getOptions = getOptions,
       _update = updatePreferences;

  final GetRegionOptionsUseCase _getOptions;
  final UpdatePreferencesUseCase _update;
  bool _isDisposed = false;
  final String _saveKey = newIdempotencyKey();

  final GenericCubit<RegionOptions?> options = GenericCubit(null);
  final GenericCubit<RegionSelection?> selection = GenericCubit(null);
  final GenericCubit<Preference?> saved = GenericCubit(null);

  Future<void> load(RegionSelection current) async {
    selection.onUpdateData(current);
    await options.load(() => _getOptions(const NoParams()));
  }

  void update(RegionSelection value) => selection.onUpdateData(value);

  Future<void> save() async {
    final s = selection.state.data;
    if (s == null || saved.state is GenericLoadingState) return;
    await saved.load(
      () => _update(
        UpdatePreferencesParams(
          preference: Preference(
            locale: s.locale,
            countrySelected: s.country,
            timezoneId: s.zoneId,
          ),
          idempotencyKey: _saveKey,
        ),
      ),
    );
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    options.close();
    selection.close();
    saved.close();
  }
}
