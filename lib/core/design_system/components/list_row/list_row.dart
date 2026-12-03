import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_focus_ring.dart';
import '../../foundation/usayd_icon.dart';
import '../../foundation/usayd_icons.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

part 'items/list_row_icon_box.dart';

/// List row (`.u-li`): leading (icon box / chip / avatar), title, subtitle,
/// trailing (mirrored chevron / value / button). Minimum 56 px; the whole
/// row is tappable when [onTap] is set.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = false,
    this.showDivider = true,
    this.selected,
    this.toggled,
  });

  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final bool showDivider;

  /// Radio-style selection state (exam options).
  final bool? selected;

  /// Switch-style state (kids toggles).
  final bool? toggled;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final glyph = leadingIcon;
    final lead =
        leading ?? (glyph == null ? null : _ListRowIconBox(icon: glyph));
    final sub = subtitle;
    final end = trailing;
    final row = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: context.mode.minTarget > UsaydSize.listRowMin
            ? context.mode.minTarget
            : UsaydSize.listRowMin,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: UsaydSpace.s12),
        child: Row(
          spacing: UsaydSpace.s14,
          children: [
            ?lead,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.title),
                  if (sub != null)
                    Text(sub, style: t.caption.copyWith(color: c.tx2)),
                ],
              ),
            ),
            ?end,
            if (showChevron)
              UsaydIcon(
                UsaydIcons.chevronRight,
                color: c.tx3,
                directional: true,
              ),
          ],
        ),
      ),
    );
    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        border: showDivider ? Border(bottom: BorderSide(color: c.line)) : null,
      ),
      child: row,
    );
    final tap = onTap;
    return Semantics(
      button: tap != null,
      selected: selected,
      toggled: toggled,
      inMutuallyExclusiveGroup: selected != null,
      child: tap == null
          ? decorated
          : UsaydFocusRing(
              radius: UsaydRadius.sm,
              child: InkWell(onTap: tap, child: decorated),
            ),
    );
  }
}
