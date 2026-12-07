import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';

/// Kids "sticker" card: a flat pastel fill, a thick ink outline and a small
/// offset ink shadow, like a sticker on paper. Dark mode drops the offset
/// (an ink shadow would vanish) and keeps a hairline.
BoxDecoration stickerDecoration(
  BuildContext context, {
  required Color color,
  required double radius,
  bool raised = true,
}) {
  final c = context.tokens;
  final ink = c.isDark ? c.lineStrong : UsaydPalette.kidsInk;
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: ink, width: c.isDark ? 1.5 : 2.5),
    boxShadow: raised && !c.isDark
        ? [BoxShadow(color: ink, offset: const Offset(0, 4))]
        : null,
  );
}
