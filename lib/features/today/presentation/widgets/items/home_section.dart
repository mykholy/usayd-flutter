part of '../home_showcase.dart';

/// Home section (`.v2-sec`): ornament star + heading, optional “see all”
/// link and an explanatory [note] under the heading.
class HomeSection extends StatelessWidget {
  const HomeSection({
    super.key,
    required this.title,
    required this.child,
    this.note,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final Widget child;
  final String? note;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final action = actionLabel;
    final caption = note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s4,
          children: [
            Row(
              spacing: UsaydSpace.s8,
              children: [
                const OrnamentStar(),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: context.type.h3),
                  ),
                ),
                // Flexible: at large text sizes the link wraps instead of
                // pushing the row past the gutter.
                if (action != null && onAction != null)
                  Flexible(
                    child: UsaydLink(label: action, onPressed: onAction),
                  ),
              ],
            ),
            if (caption != null)
              Text(caption, style: context.type.caption.copyWith(color: c.tx2)),
          ],
        ),
        child,
      ],
    );
  }
}
