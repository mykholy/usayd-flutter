part of '../home_showcase.dart';

/// Home section: an optional handwritten [kicker], a bold heading, an
/// optional “see all” link and an explanatory [note] under the heading.
class HomeSection extends StatelessWidget {
  const HomeSection({
    super.key,
    required this.title,
    required this.child,
    this.kicker,
    this.note,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final Widget child;
  final String? kicker;
  final String? note;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final action = actionLabel;
    final caption = note;
    final hand = kicker;
    final heading = context.type.h3.copyWith(
      fontWeight: FontWeight.w800,
      fontSize: 21,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s2,
          children: [
            if (hand != null)
              Text(hand, style: context.type.hand.copyWith(color: c.txAccent)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: UsaydSpace.s8,
              children: [
                Expanded(
                  flex: 2,
                  child: Semantics(
                    header: true,
                    child: Text(title, style: heading),
                  ),
                ),
                // Flexible: at large text sizes the link wraps instead of
                // pushing the row past the gutter.
                if (action != null && onAction != null)
                  Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: UsaydLink(label: action, onPressed: onAction),
                    ),
                  ),
              ],
            ),
            if (caption != null)
              Padding(
                padding: const EdgeInsets.only(top: UsaydSpace.s2),
                child: Text(
                  caption,
                  style: context.type.caption.copyWith(color: c.tx2),
                ),
              ),
          ],
        ),
        child,
      ],
    );
  }
}
