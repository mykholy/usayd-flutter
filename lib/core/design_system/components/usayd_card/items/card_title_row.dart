part of '../usayd_card.dart';

class _CardTitleRow extends StatelessWidget {
  const _CardTitleRow({required this.title, this.icon, this.trailing});

  final String title;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final glyph = icon;
    final end = trailing;
    return Row(
      spacing: UsaydSpace.s12,
      children: [
        if (glyph != null)
          Container(
            width: UsaydSize.iconBox,
            height: UsaydSize.iconBox,
            decoration: BoxDecoration(
              color: c.bgSubtle,
              borderRadius: BorderRadius.circular(UsaydRadius.ico),
            ),
            child: Icon(glyph, size: UsaydSize.iconM, color: c.tx2),
          ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: context.type.h3),
          ),
        ),
        ?end,
      ],
    );
  }
}
