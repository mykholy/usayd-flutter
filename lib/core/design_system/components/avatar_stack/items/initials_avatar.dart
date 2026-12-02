part of '../avatar_stack.dart';

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.text, this.more = false});

  final String text;
  final bool more;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Container(
      width: UsaydSize.avatar,
      height: UsaydSize.avatar,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: more ? c.bgSubtle : c.lock,
        border: Border.all(color: c.bgRaised, width: 2),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: context.type.labelS.copyWith(
          color: more ? c.tx : c.bgRaised,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
