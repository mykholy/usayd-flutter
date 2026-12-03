import 'package:material_ui/material_ui.dart';

import '../../config/interface_mode.dart';
import '../tokens/usayd_colors.dart';
import '../tokens/usayd_mode_tokens.dart';
import '../tokens/usayd_spacing.dart';
import '../tokens/usayd_typography.dart';

part 'items/color_scheme.dart';
part 'items/component_themes.dart';

/// Assembles [ThemeData] with the Usayd token extensions.
abstract final class UsaydTheme {
  /// Builds a theme for [brightness], [mode] and language.
  static ThemeData build({
    required Brightness brightness,
    InterfaceMode mode = InterfaceMode.pro,
    bool arabic = true,
    bool highContrast = false,
  }) {
    final colors = switch ((brightness, highContrast)) {
      (Brightness.light, false) => UsaydColors.light,
      (Brightness.light, true) => UsaydColors.lightHighContrast,
      (Brightness.dark, false) => UsaydColors.dark,
      (Brightness.dark, true) => UsaydColors.darkHighContrast,
    };
    final type = UsaydTypography.build(
      arabic: arabic,
      color: colors.tx,
      mode: mode,
    );
    final modeTokens = UsaydMode.of(mode);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: _colorScheme(colors),
      scaffoldBackgroundColor: colors.bgPage,
      canvasColor: colors.bgPage,
      fontFamily: type.body.fontFamily,
      fontFamilyFallback: type.body.fontFamilyFallback,
      textTheme: _textTheme(type),
      dividerTheme: DividerThemeData(
        color: colors.line,
        thickness: UsaydSize.hairline,
        space: UsaydSize.hairline,
      ),
      bottomSheetTheme: _bottomSheetTheme(colors),
      dialogTheme: _dialogTheme(colors, type),
      switchTheme: _switchTheme(colors),
      checkboxTheme: _checkboxTheme(colors),
      radioTheme: _radioTheme(colors),
      tooltipTheme: _tooltipTheme(colors, type),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.lamp),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: InkSparkle.splashFactory,
      extensions: [colors, type, modeTokens],
    );
  }

  /// Light parchment theme.
  static ThemeData light([InterfaceMode mode = InterfaceMode.pro]) =>
      build(brightness: Brightness.light, mode: mode);

  /// Dark night theme.
  static ThemeData dark([InterfaceMode mode = InterfaceMode.pro]) =>
      build(brightness: Brightness.dark, mode: mode);
}
