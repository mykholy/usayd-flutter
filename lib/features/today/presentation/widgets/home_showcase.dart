import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../shared/widgets/context_format.dart';
import '../../domain/entities/today_entities.dart';

part 'items/featured_teacher_card.dart';
part 'items/home_section.dart';
part 'items/home_shortcut_tile.dart';
part 'items/plan_offer_card.dart';
part 'items/plan_price_text.dart';
part 'items/teacher_portrait.dart';

/// Tile tone for the zellige shortcuts and plan badges: a status pair from
/// the tokens, so every tile follows light/dark and high contrast.
enum HomeTone { brand, info, ai, warn, clay, ok }

extension HomeToneColors on HomeTone {
  (Color bg, Color fg) colors(UsaydColors c) => switch (this) {
    HomeTone.brand => (c.bgBrandSoft, c.txBrand),
    HomeTone.info => (c.infoBg, c.info),
    HomeTone.ai => (c.aiBg, c.ai),
    HomeTone.warn => (c.warnBg, c.warn),
    HomeTone.clay => (c.clayBg, c.clay),
    HomeTone.ok => (c.okBg, c.ok),
  };
}

/// Tier badge for a plan by its position in the catalogue (decorative).
(IconData, HomeTone) planBadge(int index) => switch (index) {
  0 => (UsaydIcons.sprout, HomeTone.ok),
  1 => (UsaydIcons.bookOpen, HomeTone.brand),
  _ => (UsaydIcons.flame, HomeTone.clay),
};
