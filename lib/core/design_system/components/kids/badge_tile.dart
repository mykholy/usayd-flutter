import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_illustration.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import 'sticker_decoration.dart';

/// Badge card (`.k-badgecard`): earned or locked medal art, title, caption.
/// Badges are private and non-monetary (D-36 catalogue is owner content).
class BadgeTile extends StatelessWidget {
  const BadgeTile({
    super.key,
    required this.asset,
    required this.title,
    required this.caption,
    required this.earned,
  });

  /// Earned or `-locked` SVG, chosen by the caller.
  final String asset;
  final String title;
  final String caption;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    return Semantics(
      label: '$title, $caption',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: UsaydSpace.s16,
          horizontal: UsaydSpace.s10,
        ),
        decoration: stickerDecoration(
          context,
          color: earned ? c.warnBg : c.bgSubtle,
          radius: 24,
          raised: earned,
        ),
        child: Column(
          spacing: UsaydSpace.s6,
          children: [
            Opacity(
              opacity: earned ? 1 : 0.85,
              child: UsaydIllustration(asset, width: 84, height: 84),
            ),
            Text(title, textAlign: TextAlign.center, style: t.title),
            Text(
              caption,
              textAlign: TextAlign.center,
              style: t.caption.copyWith(color: c.tx2),
            ),
          ],
        ),
      ),
    );
  }
}
