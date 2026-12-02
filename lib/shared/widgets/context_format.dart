import 'package:flutter/widgets.dart';

import '../../core/contracts/api_contract.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/l10n/usayd_format.dart';

/// Locale-aware formatting helpers for screens.
extension ContextFormat on BuildContext {
  String get languageCode => Localizations.localeOf(this).languageCode;

  UsaydFormat get fmt => UsaydFormat(languageCode);

  /// Picks the right language of source content (catalogue, sample data).
  String loc(LocalizedText text) => text.of(languageCode);

  /// Localised city for an IANA zone (design zones), else the id's city.
  String cityFor(String zoneId) {
    final l10n = AppLocalizations.of(this);
    return switch (zoneId) {
      'Asia/Riyadh' => l10n.cityRiyadh,
      'Africa/Cairo' => l10n.cityCairo,
      _ => zoneId.split('/').last.replaceAll('_', ' '),
    };
  }
}
