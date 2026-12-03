import 'package:material_ui/material_ui.dart';
import '../../foundation/usayd_icons.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

/// Helper or error line under a field. Errors carry an alert icon (colour
/// never alone) and are announced as a live region.
class FieldMessage extends StatelessWidget {
  const FieldMessage({super.key, this.error, this.helper});

  final String? error;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type.caption;
    final err = error;
    final help = helper;
    if (err != null) {
      return Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: UsaydSpace.s6,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                UsaydIcons.circleAlert,
                size: UsaydSize.iconS - 2,
                color: c.err,
              ),
            ),
            Expanded(
              child: Text(
                err,
                style: t.copyWith(color: c.err, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );
    }
    if (help == null) return const SizedBox.shrink();
    return Text(help, style: t.copyWith(color: c.tx2));
  }
}
