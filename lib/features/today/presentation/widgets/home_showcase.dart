import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/base/dependency_injection.dart';
import '../../../../core/config/feature_flags.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../shared/widgets/context_format.dart';
import '../../../auth/presentation/child_account.dart';
import '../../domain/entities/today_entities.dart';

part 'items/featured_teacher_card.dart';
part 'items/home_section.dart';
part 'items/home_shortcut_tile.dart';
part 'items/plan_includes_card.dart';
part 'items/plan_price_text.dart';
part 'items/plans_chart.dart';
part 'items/plans_stack.dart';
part 'items/teacher_mini_card.dart';
part 'items/teacher_portrait.dart';

/// Tile tone for the shortcut and plan badges: a status pair from the
/// tokens, so every tile follows light/dark and high contrast.
enum HomeTone { brand, info, ai, warn, clay, ok, ink, lamp }

extension HomeToneColors on HomeTone {
  (Color bg, Color fg) colors(UsaydColors c) => switch (this) {
    HomeTone.brand => (c.bgBrandSoft, c.txBrand),
    HomeTone.info => (c.infoBg, c.info),
    HomeTone.ai => (c.aiBg, c.ai),
    HomeTone.warn => (c.warnBg, c.warn),
    HomeTone.clay => (c.clayBg, c.clay),
    HomeTone.ok => (c.okBg, c.ok),
    HomeTone.ink => (c.bgBrand, c.txOnBrand),
    HomeTone.lamp => (c.lamp, c.onLamp),
  };
}

/// Tier doodle for a plan by its position in the catalogue (decorative):
/// a sprout, a rocket, a summit, then a trophy.
(IconData, HomeTone) planBadge(int index) => switch (index) {
  0 => (UsaydIcons.sprout, HomeTone.warn),
  1 => (UsaydIcons.rocket, HomeTone.ok),
  2 => (UsaydIcons.mountain, HomeTone.warn),
  _ => (UsaydIcons.trophy, HomeTone.ok),
};
