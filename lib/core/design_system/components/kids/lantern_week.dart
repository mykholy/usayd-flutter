import 'package:material_ui/material_ui.dart';
import '../../foundation/usayd_icons.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

part 'items/lantern_day.dart';

/// One day of the lantern week.
class LanternDay {
  const LanternDay({required this.label, required this.lit});

  final String label;
  final bool lit;
}

/// Seven lanterns (`.k-week`): lit = days read. Missed days stay unlit and
/// progress is never reset (FR-ENG-004).
class LanternWeek extends StatelessWidget {
  const LanternWeek({super.key, required this.days, required this.caption});

  final List<LanternDay> days;
  final String caption;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: UsaydSpace.s12,
    children: [
      ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Seven 36 px lanterns need 252 px; narrower rows (320 px
            // phones) scale them down instead of overflowing.
            for (final d in days)
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _LanternDayTile(day: d),
                ),
              ),
          ],
        ),
      ),
      Text(
        caption,
        style: context.type.bodyS.copyWith(color: context.tokens.tx2),
      ),
    ],
  );
}
