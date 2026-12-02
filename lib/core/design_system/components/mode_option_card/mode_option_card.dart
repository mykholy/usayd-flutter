import 'package:material_ui/material_ui.dart';
import '../../foundation/usayd_icons.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';
import '../status_chip/status_chip.dart';

part 'items/mode_preview.dart';
part 'items/preview_block.dart';

/// Which mini preview the card shows (`.u-modeprev.*`).
enum ModePreviewKind { kids, pro }

/// Radio card for the app-style chooser (`.u-modeopt`), large target.
class ModeOptionCard extends StatelessWidget {
  const ModeOptionCard({
    super.key,
    required this.title,
    required this.ageLabel,
    required this.description,
    required this.preview,
    required this.selected,
    required this.onTap,
    this.suggestedLabel,
  });

  final String title;
  final String ageLabel;
  final String description;
  final ModePreviewKind preview;
  final bool selected;
  final VoidCallback? onTap;

  /// “Suggested for your age” when the age band matches.
  final String? suggestedLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final suggested = suggestedLabel;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: Material(
        color: c.bgRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(UsaydRadius.lg),
          side: BorderSide(
            color: selected ? c.txAccent : c.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(UsaydRadius.lg),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 96),
            child: Padding(
              padding: const EdgeInsets.all(UsaydSpace.s14),
              child: Row(
                spacing: UsaydSpace.s14,
                children: [
                  Icon(
                    selected ? UsaydIcons.circleDot : UsaydIcons.circle,
                    color: selected ? c.brass : c.lineStrong,
                  ),
                  _ModePreview(kind: preview),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: UsaydSpace.s6,
                      children: [
                        Wrap(
                          spacing: UsaydSpace.s6,
                          runSpacing: UsaydSpace.s4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(title, style: t.title),
                            StatusChip(label: ageLabel, tone: ChipTone.brand),
                            if (suggested != null)
                              StatusChip(label: suggested, tone: ChipTone.ok),
                          ],
                        ),
                        Text(
                          description,
                          style: t.bodyS.copyWith(color: c.tx2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
