import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import 'usayd_colors.dart';
import 'usayd_mode_tokens.dart';
import 'usayd_motion.dart';
import 'usayd_typography.dart';

/// Token access for widgets: `context.tokens`, `context.type`, `context.mode`,
/// `context.motion`, `context.l10n`.
extension UsaydTokenContext on BuildContext {
  /// Semantic colours.
  UsaydColors get tokens =>
      Theme.of(this).extension<UsaydColors>() ?? UsaydColors.light;

  /// Type scale for the current locale and mode.
  UsaydTypography get type => Theme.of(this).extension<UsaydTypography>()!;

  /// Age-adaptive tokens.
  UsaydMode get mode => Theme.of(this).extension<UsaydMode>() ?? UsaydMode.pro;

  /// Motion honouring `disableAnimations` and the mode's motion level.
  UsaydMotion get motion {
    final reduce = MediaQuery.maybeDisableAnimationsOf(this) ?? false;
    return reduce ? UsaydMotion.reduced : mode.motion;
  }

  /// Generated localizations.
  AppLocalizations get l10n => AppLocalizations.of(this);

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
}
