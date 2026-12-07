part of '../chat_thread_screen.dart';

/// What the cards can ask of the thread (USYD-768).
typedef _CardActions = ({
  DateTime Function() now,
  ValueChanged<ChatMessage> homework,
  ValueChanged<ChatMessage> passage,
  ValueChanged<ChatMessage> media,
});

/// The thread's side of the cards: the learner marks homework done (or
/// not, again), a passage opens in a sheet, and a photo, a video or a file
/// says it opens with the media integration (signed URLs, USYD-757).
mixin _ThreadCards on State<_ThreadList> {
  late final _CardActions _cards = (
    now: widget.viewModel.now,
    homework: (m) => unawaited(_toggleHomework(m)),
    passage: (m) => unawaited(_showPassage(context, m)),
    media: (_) => widget.say(UsaydIcons.info, context.l10n.chatMediaSoon),
  );

  Future<void> _toggleHomework(ChatMessage m) async {
    final body = m.body;
    if (body is! HomeworkBody) return;
    unawaited(HapticFeedback.selectionClick());
    final saved = await widget.viewModel.markHomework(m, done: !body.done);
    if (!saved && mounted) {
      widget.say(UsaydIcons.circleAlert, context.l10n.chatActionFailed);
    }
  }
}

/// A card's first line: its kind, and a status at the end.
class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.icon,
    required this.label,
    required this.mine,
    this.status,
  });

  final IconData icon;
  final String label;
  final bool mine;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final status = this.status;
    return Row(
      spacing: UsaydSpace.s6,
      children: [
        UsaydIcon(
          icon,
          size: UsaydSize.iconS,
          color: mine ? c.lamp : c.txBrand,
        ),
        Expanded(
          child: Text(
            label,
            style: context.type.labelS.copyWith(
              color: mine ? c.txOnBrand : c.tx,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ?status,
      ],
    );
  }
}

/// A card's action, as wide as the card and never under the touch minimum.
/// Outlined; [on] fills it in the success tone (homework marked done).
class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.icon,
    required this.label,
    required this.mine,
    required this.onTap,
    this.on = false,
  });

  final IconData icon;
  final String label;
  final bool mine;
  final VoidCallback onTap;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final accent = mine ? c.lamp : c.txBrand;
    final fg = on ? c.ok : (mine ? c.txOnBrand : c.txBrand);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(UsaydRadius.full),
      side: on ? BorderSide.none : BorderSide(color: accent),
    );
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: ShapeDecoration(shape: shape, color: on ? c.okBg : null),
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: UsaydSize.touchMin),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: UsaydSpace.s6,
              children: [
                UsaydIcon(icon, size: UsaydSize.iconS, color: fg),
                Flexible(
                  child: Text(
                    label,
                    style: context.type.labelS.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
