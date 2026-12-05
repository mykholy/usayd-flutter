part of '../inbox_screen.dart';

/// Unread count pill: lamp, or quiet grey when the conversation is muted.
class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count, required this.muted});

  final int count;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final text = count > 99 ? '99+' : count.toString();
    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: UsaydSpace.s6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: muted ? c.bgSubtle : c.lamp,
        borderRadius: BorderRadius.circular(UsaydRadius.full),
      ),
      child: Text(
        context.fmt.digits(text),
        style: context.type.labelS.copyWith(
          color: muted ? c.tx2 : c.onLamp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
