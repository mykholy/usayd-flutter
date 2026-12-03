import 'package:material_ui/material_ui.dart';

part 'items/usayd_colors_light.dart';
part 'items/usayd_colors_dark.dart';
part 'items/usayd_colors_lerp.dart';
part 'items/usayd_palette.dart';

/// Semantic colour tokens — light “Parchment” / dark “Night”.
///
/// Source: `02_design_system/tokens.color.v0.4.json`, `usayd-ui.css` (v0.4–v0.9).
/// Lamp gold is never text on parchment; use [txAccent] / [brass].
@immutable
class UsaydColors extends ThemeExtension<UsaydColors> {
  const UsaydColors({
    required this.brightness,
    required this.bgPage,
    required this.bgRaised,
    required this.bgSubtle,
    required this.bgSunken,
    required this.bgBrand,
    required this.bgBrandSoft,
    required this.bgAccentSoft,
    required this.tx,
    required this.tx2,
    required this.tx3,
    required this.txBrand,
    required this.txAccent,
    required this.txOnBrand,
    required this.txOnBrand2,
    required this.line,
    required this.lineStrong,
    required this.act,
    required this.actHover,
    required this.onAct,
    required this.lamp,
    required this.onLamp,
    required this.brass,
    required this.focus,
    required this.canopy,
    required this.book,
    required this.ok,
    required this.okBg,
    required this.err,
    required this.errBg,
    required this.onErr,
    required this.warn,
    required this.warnBg,
    required this.info,
    required this.infoBg,
    required this.clay,
    required this.clayBg,
    required this.ai,
    required this.aiBg,
    required this.lock,
    required this.lockBg,
    required this.glass,
    required this.kidsNight,
  });

  final Brightness brightness;
  final Color bgPage, bgRaised, bgSubtle, bgSunken;
  final Color bgBrand, bgBrandSoft, bgAccentSoft;
  final Color tx, tx2, tx3, txBrand, txAccent, txOnBrand, txOnBrand2;
  final Color line, lineStrong;
  final Color act, actHover, onAct, lamp, onLamp, brass, focus;
  final Color canopy, book;
  final Color ok, okBg, err, errBg, onErr, warn, warnBg, info, infoBg;
  final Color clay, clayBg, ai, aiBg, lock, lockBg;

  /// App bar / sheet glass (`--glass`).
  final Color glass;

  /// Kids-mode header night (`[data-mode=kids] .u-mhead`).
  final Color kidsNight;

  static const UsaydColors light = _light;
  static const UsaydColors dark = _dark;

  /// High-contrast sets (`UserPreferences.highContrast`). Derived from the base
  /// tokens by promoting secondary text and hairlines; pending design sign-off.
  static const UsaydColors lightHighContrast = _lightHighContrast;
  static const UsaydColors darkHighContrast = _darkHighContrast;

  bool get isDark => brightness == Brightness.dark;

  /// Resting elevation (`--sh-1`).
  List<BoxShadow> get sh1 => isDark ? _shadow1Dark : _shadow1Light;

  /// Raised elevation (`--sh-2`).
  List<BoxShadow> get sh2 => isDark ? _shadow2Dark : _shadow2Light;

  /// Lamp halo on night surfaces only (≤ 18 % opacity).
  Color get lampHalo => lamp.withValues(alpha: isDark ? 0.12 : 0.16);

  @override
  UsaydColors copyWith() => this;

  @override
  UsaydColors lerp(ThemeExtension<UsaydColors>? other, double t) =>
      other is UsaydColors ? _lerpColors(this, other, t) : this;
}
