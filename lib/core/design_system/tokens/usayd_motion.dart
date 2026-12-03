import 'package:flutter/animation.dart';

/// Motion tokens (`MOTION_AND_ILLUSTRATION.md`, §5.4 of the UI build prompt).
///
/// Use [UsaydMotion.reduced] when `MediaQuery.disableAnimations` is set:
/// every decorative duration collapses to zero and state changes
/// are instant. Motion never carries meaning on its own.
class UsaydMotion {
  const UsaydMotion._({required this.enabled, required this.gentle});

  /// Standard motion (Professional).
  static const UsaydMotion standard = UsaydMotion._(
    enabled: true,
    gentle: false,
  );

  /// Gentle motion (Kids) — slower loops, same rules.
  static const UsaydMotion gentleMotion = UsaydMotion._(
    enabled: true,
    gentle: true,
  );

  /// No decorative motion.
  static const UsaydMotion reduced = UsaydMotion._(
    enabled: false,
    gentle: false,
  );

  final bool enabled;
  final bool gentle;

  static const Curve standardCurve = Cubic(0.2, 0, 0, 1);
  static const Curve ease = Cubic(0.2, 0.7, 0.2, 1);

  Duration _d(int ms) => enabled ? Duration(milliseconds: ms) : Duration.zero;

  Duration get fast => _d(120);
  Duration get base => _d(180);
  Duration get slow => _d(220);
  Duration get press => _d(180);
  Duration get rise => _d(700);
  Duration get riseStagger => _d(70);
  Duration get riseStaggerMax => _d(280);
  Duration get progressFill => _d(1300);
  Duration get slideReset => _d(300);
  Duration get slideExit => _d(350);
  Duration get lampGlow => _d(gentle ? 5200 : 4200);
  Duration get lampSway => _d(6500);
  Duration get twinkle => _d(3600);
  Duration get shimmer => _d(1500);
  Duration get chevron => _d(1600);
  Duration get lampDot => _d(1400);

  /// Translate distance for section rise (14 → 0).
  double get riseOffset => enabled ? 14 : 0;

  /// Button press scale.
  double get pressScale => enabled ? 0.97 : 1;
}
