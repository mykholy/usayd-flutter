import 'package:material_ui/material_ui.dart';

import '../../config/interface_mode.dart';
import 'usayd_motion.dart';

/// Header treatment per interface mode.
enum HeaderVariant { kids, pro }

/// Age-adaptive presentation tokens (`AGE_ADAPTIVE_UI.md`, §5.5).
///
/// Presentation only: a mode never unlocks permissions or API scopes.
@immutable
class UsaydMode extends ThemeExtension<UsaydMode> {
  const UsaydMode._({
    required this.mode,
    required this.buttonHeight,
    required this.minTarget,
    required this.cardRadius,
    required this.header,
    required this.motion,
  });

  /// Tokens for [mode].
  factory UsaydMode.of(InterfaceMode mode) => switch (mode) {
    InterfaceMode.kids => kids,
    InterfaceMode.pro => pro,
  };

  static const kids = UsaydMode._(
    mode: InterfaceMode.kids,
    buttonHeight: 56,
    minTarget: 56,
    cardRadius: 24,
    header: HeaderVariant.kids,
    motion: UsaydMotion.gentleMotion,
  );

  static const pro = UsaydMode._(
    mode: InterfaceMode.pro,
    buttonHeight: 52,
    minTarget: 44,
    cardRadius: 20,
    header: HeaderVariant.pro,
    motion: UsaydMotion.standard,
  );

  final InterfaceMode mode;

  /// Height of large primary buttons.
  final double buttonHeight;

  /// Minimum interactive target (44 / 56).
  final double minTarget;
  final double cardRadius;
  final HeaderVariant header;
  final UsaydMotion motion;

  bool get isKids => mode == InterfaceMode.kids;

  @override
  UsaydMode copyWith() => this;

  @override
  UsaydMode lerp(ThemeExtension<UsaydMode>? other, double t) =>
      other is UsaydMode && t >= 0.5 ? other : this;
}
