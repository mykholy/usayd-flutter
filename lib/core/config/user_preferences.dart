import 'package:material_ui/material_ui.dart';

import '../localization/app_locale.dart';
import 'interface_mode.dart';

/// User preferences with strict separation: `locale` (language) is
/// independent of `marketCountry`, `currency` and `timezone`.
/// Source: `LOCALIZATION_AR_EN.md`, `02_locale_independence.mmd`.
@immutable
class UserPreferences {
  final AppLocale locale;
  final ThemeMode themeMode;
  final InterfaceMode interfaceMode;
  final String marketCountry;
  final String currency;
  final String timezone;
  final bool highContrast;

  const UserPreferences({
    this.locale = AppLocale.ar,
    this.themeMode = ThemeMode.system,
    this.interfaceMode = InterfaceMode.pro,
    this.marketCountry = 'SA',
    this.currency = 'SAR',
    this.timezone = 'Asia/Riyadh',
    this.highContrast = false,
  });

  TextDirection get textDirection => locale.textDirection;
  bool get isRtl => locale.isRtl;

  /// Factory for guest / default initial setup.
  factory UserPreferences.defaults() => const UserPreferences();

  /// Copy with replaced fields. Changing [locale] never touches market,
  /// currency or timezone.
  UserPreferences copyWith({
    AppLocale? locale,
    ThemeMode? themeMode,
    InterfaceMode? interfaceMode,
    String? marketCountry,
    String? currency,
    String? timezone,
    bool? highContrast,
  }) {
    return UserPreferences(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      interfaceMode: interfaceMode ?? this.interfaceMode,
      marketCountry: marketCountry ?? this.marketCountry,
      currency: currency ?? this.currency,
      timezone: timezone ?? this.timezone,
      highContrast: highContrast ?? this.highContrast,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserPreferences &&
        other.locale == locale &&
        other.themeMode == themeMode &&
        other.interfaceMode == interfaceMode &&
        other.marketCountry == marketCountry &&
        other.currency == currency &&
        other.timezone == timezone &&
        other.highContrast == highContrast;
  }

  @override
  int get hashCode => Object.hash(
    locale,
    themeMode,
    interfaceMode,
    marketCountry,
    currency,
    timezone,
    highContrast,
  );
}
