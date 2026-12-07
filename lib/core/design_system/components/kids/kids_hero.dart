import 'package:material_ui/material_ui.dart';

import '../../../constants/asset_paths.dart';
import '../../foundation/surface_tone.dart';
import '../../foundation/usayd_illustration.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import 'kids_stars_chip.dart';

/// Kids hero (`.u-mhero` + `.k-hi` + `.k-scene`): greeting, stars chip and
/// the faceless festive night scene (decorative).
class KidsHero extends StatelessWidget {
  const KidsHero({
    super.key,
    required this.title,
    this.chipLabel,
    this.leading,
    this.showScene = false,
    this.footer,
  });

  final String title;
  final String? chipLabel;

  /// Optional avatar before the title (K11).
  final Widget? leading;
  final bool showScene;

  /// Optional content under the chip (K05 progress bar).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final chip = chipLabel;
    final lead = leading;
    final foot = footer;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: UsaydSpace.s8,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.type.h1.copyWith(
              color: context.surfaceTx,
              fontSize: 30,
              height: 40 / 30,
            ),
          ),
        ),
        if (chip != null) KidsStarsChip(label: chip),
        ?foot,
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s8,
      children: [
        if (lead != null)
          Row(
            spacing: UsaydSpace.s14,
            children: [
              lead,
              Expanded(child: heading),
            ],
          )
        else
          heading,
        if (showScene)
          const UsaydIllustration(UsaydAssets.kidsScene, height: 150),
      ],
    );
  }
}
