import 'package:material_ui/material_ui.dart';

import '../../foundation/night_surface.dart';
import '../../foundation/usayd_illustration.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_mode_tokens.dart';
import '../../tokens/usayd_spacing.dart';

/// Compact night banner (`.u-banner.compact`): heading + line + spot art.
class NightBanner extends StatelessWidget {
  const NightBanner({
    super.key,
    required this.title,
    required this.body,
    required this.illustration,
    this.isScreenHeading = true,
  });

  final String title;
  final String body;
  final String illustration;
  final bool isScreenHeading;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    return NightSurface(
      variant: HeaderVariant.pro,
      borderRadius: BorderRadius.circular(UsaydRadius.md),
      child: Padding(
        padding: const EdgeInsets.all(UsaydSpace.s16),
        child: Row(
          spacing: UsaydSpace.s10,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: UsaydSpace.s4,
                children: [
                  Semantics(
                    header: isScreenHeading,
                    child: Text(
                      title,
                      style: t.h3.copyWith(color: c.txOnBrand),
                    ),
                  ),
                  Text(body, style: t.bodyS.copyWith(color: c.txOnBrand2)),
                ],
              ),
            ),
            UsaydIllustration(illustration, width: 104, height: 78),
          ],
        ),
      ),
    );
  }
}
