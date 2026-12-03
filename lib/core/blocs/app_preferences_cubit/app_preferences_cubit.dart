import 'package:material_ui/material_ui.dart';

import '../../config/interface_mode.dart';
import '../../config/user_preferences.dart';
import '../../localization/app_locale.dart';
import '../generic_cubit/generic_cubit.dart';

/// App-wide presentation preferences: language, theme, app style and
/// contrast. Changing language never changes market,
/// currency, times or the mode; changing mode never touches permissions.
class AppPreferencesCubit extends GenericCubit<UserPreferences> {
  AppPreferencesCubit([UserPreferences? initial])
    : super(initial ?? const UserPreferences());

  void setLocale(AppLocale locale) =>
      onUpdateData(state.data.copyWith(locale: locale));

  void setThemeMode(ThemeMode mode) =>
      onUpdateData(state.data.copyWith(themeMode: mode));

  void setInterfaceMode(InterfaceMode mode) =>
      onUpdateData(state.data.copyWith(interfaceMode: mode));

  void setHighContrast(bool value) =>
      onUpdateData(state.data.copyWith(highContrast: value));

  /// Region edit (UX-GLOB-017): each setting independent.
  void setRegion({
    AppLocale? locale,
    String? country,
    String? currency,
    String? timezone,
  }) => onUpdateData(
    state.data.copyWith(
      locale: locale,
      marketCountry: country,
      currency: currency,
      timezone: timezone,
    ),
  );

  /// Header theme toggle: flips light/dark from the effective brightness.
  void toggleTheme(Brightness current) => setThemeMode(
    current == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
  );

  void replace(UserPreferences preferences) => onUpdateData(preferences);
}
