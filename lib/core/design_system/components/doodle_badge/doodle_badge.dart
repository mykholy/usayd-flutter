import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_icon.dart';
import '../../tokens/token_context.dart';

/// Hand-drawn style badge: an ink line icon sitting over a soft pastel blob
/// that is nudged towards the bottom-start corner, like a marker swatch
/// behind a doodle. Decorative — the surrounding text carries the meaning.
class DoodleBadge extends StatelessWidget {
  const DoodleBadge({
    super.key,
    required this.icon,
    required this.blob,
    this.size = 56,
    this.color,
  });

  final IconData icon;

  /// Blob colour, usually a soft status background (`okBg`, `warnBg`…).
  final Color blob;
  final double size;

  /// Glyph colour; ink text colour by default.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final blobSize = size * 0.62;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            PositionedDirectional(
              start: size * 0.1,
              bottom: size * 0.08,
              child: Container(
                width: blobSize,
                height: blobSize,
                decoration: BoxDecoration(color: blob, shape: BoxShape.circle),
              ),
            ),
            Center(
              child: UsaydIcon(
                icon,
                size: size * 0.54,
                color: color ?? context.tokens.tx,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
