import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import '../doodle_badge/doodle_badge.dart';

part 'items/card_title_row.dart';

/// Surface variants (`.u-card`, `.u-card.feat`, `.u-card.night`).
enum UsaydCardVariant { raised, featured, night }

/// Raised card. Radius follows the mode (Kids 28, else 24). Optional [title] row with [icon] (heading semantics).
class UsaydCard extends StatelessWidget {
  const UsaydCard({
    super.key,
    required this.child,
    this.title,
    this.icon,
    this.trailing,
    this.variant = UsaydCardVariant.raised,
    this.padding = const EdgeInsets.all(UsaydSpace.s20),
    this.fill = false,
  });

  final Widget child;
  final String? title;
  final IconData? icon;
  final Widget? trailing;
  final UsaydCardVariant variant;
  final EdgeInsetsGeometry padding;

  /// Expands [child] to the card's height. Only for parents that give a
  /// bounded height (e.g. equal-height rails under `IntrinsicHeight`), so a
  /// `Spacer` inside the child can pin actions to the bottom.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final mode = context.mode;
    final (bg, border) = switch (variant) {
      UsaydCardVariant.raised => (c.bgRaised, c.line),
      UsaydCardVariant.featured => (c.bgSubtle, c.bgSubtle),
      UsaydCardVariant.night => (c.bgBrand, c.bgBrand),
    };
    final heading = title;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(mode.cardRadius),
        border: Border.all(color: border, width: UsaydSize.hairline),
        boxShadow: variant == UsaydCardVariant.raised ? c.sh1 : null,
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: variant == UsaydCardVariant.night ? c.txOnBrand : c.tx,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s12,
          children: [
            if (heading != null)
              _CardTitleRow(title: heading, icon: icon, trailing: trailing),
            if (fill) Expanded(child: child) else child,
          ],
        ),
      ),
    );
  }
}
