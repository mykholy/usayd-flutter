import 'package:material_ui/material_ui.dart';

import '../tokens/token_context.dart';

/// Tells a subtree whether it is painted on a night surface (dark header,
/// night banner) or on paper, so shared hero content picks readable colours.
///
/// [NightSurface] and [PaperSurface] provide it. Without an ancestor the
/// subtree counts as night: glass controls were designed for night surfaces.
class SurfaceTone extends InheritedWidget {
  const SurfaceTone({super.key, required this.night, required super.child});

  final bool night;

  static bool nightOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SurfaceTone>()?.night ?? true;

  @override
  bool updateShouldNotify(SurfaceTone oldWidget) => night != oldWidget.night;
}

/// Surface-aware text colours for header heroes.
extension SurfaceToneContext on BuildContext {
  /// True on a night surface (or outside any surface).
  bool get onNight => SurfaceTone.nightOf(this);

  /// Primary text on the current surface.
  Color get surfaceTx => onNight ? tokens.txOnBrand : tokens.tx;

  /// Secondary text on the current surface.
  Color get surfaceTx2 => onNight ? tokens.txOnBrand2 : tokens.tx2;
}
