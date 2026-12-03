import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/features/preferences/domain/entities/preferences_entities.dart';
import 'package:usayd_flutter/features/preferences/domain/usecases/get_age_band_usecase.dart';
import 'package:usayd_flutter/features/preferences/domain/usecases/update_preferences_usecase.dart';

/// UX-MOBILE-012 · patch__api_v1_me_preferences (`ui_mode`, C-04).
///
/// The default comes only from the sign-up age band. `ui_mode` is sent
/// only when `proposed_api_v1` is on; otherwise the choice stays on device.
class AppStyleViewModel {
  AppStyleViewModel({
    required GetAgeBandUseCase getAgeBand,
    required UpdatePreferencesUseCase updatePreferences,
    required FeatureFlags flags,
  }) : _getAgeBand = getAgeBand,
       _update = updatePreferences,
       _flags = flags;

  final GetAgeBandUseCase _getAgeBand;
  final UpdatePreferencesUseCase _update;
  final FeatureFlags _flags;
  bool _isDisposed = false;
  final String _saveKey = newIdempotencyKey();

  final GenericCubit<AgeBand?> ageBand = GenericCubit(null);
  final GenericCubit<InterfaceMode?> selected = GenericCubit(null);
  final GenericCubit<bool> saved = GenericCubit(false);

  Future<void> load(InterfaceMode current) async {
    selected.onUpdateData(current);
    await ageBand.load(() => _getAgeBand(const NoParams()));
  }

  void select(InterfaceMode mode) => selected.onUpdateData(mode);

  /// Mode suggested for the sign-up age band (D-35). Kids for the kids
  /// band; Professional for everyone else, including the server's legacy
  /// `simple` band (the app no longer has a Simple style).
  static InterfaceMode suggestedFor(AgeBand? band) =>
      band == AgeBand.kids ? InterfaceMode.kids : InterfaceMode.pro;

  /// Under-13 learners need the guardian PIN to change the style.
  bool get needsGuardian => ageBand.state.data == AgeBand.kids;

  Future<void> save() async {
    final mode = selected.state.data;
    if (mode == null) return;
    if (!_flags.proposedApiV1) {
      saved.onUpdateData(true);
      return;
    }
    await saved.load(() async {
      await _update(
        UpdatePreferencesParams(
          preference: Preference(uiMode: _wire(mode)),
          idempotencyKey: _saveKey,
        ),
      );
      return true;
    });
  }

  static String _wire(InterfaceMode m) => switch (m) {
    InterfaceMode.kids => 'kids',
    InterfaceMode.pro => 'professional',
  };

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    ageBand.close();
    selected.close();
    saved.close();
  }
}
