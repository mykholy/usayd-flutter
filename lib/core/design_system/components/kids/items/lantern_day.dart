part of '../lantern_week.dart';

class _LanternDayTile extends StatelessWidget {
  const _LanternDayTile({required this.day});

  final LanternDay day;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Column(
      spacing: UsaydSpace.s4,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: day.lit ? c.lamp : c.bgSubtle,
            borderRadius: BorderRadius.circular(UsaydRadius.ico),
            border: day.lit ? null : Border.all(color: c.line),
            boxShadow: day.lit
                ? [
                    BoxShadow(
                      color: c.lamp.withValues(alpha: 0.7),
                      blurRadius: 14,
                    ),
                  ]
                : null,
          ),
          child: Icon(
            UsaydIcons.flame,
            size: UsaydSize.iconS + 2,
            color: day.lit ? c.onLamp : c.tx3,
          ),
        ),
        Text(
          day.label,
          style: context.type.caption.copyWith(
            color: day.lit ? c.tx : c.tx2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
