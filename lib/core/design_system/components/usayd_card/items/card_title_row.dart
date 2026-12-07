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
          // Paper style: an ink doodle over a soft yellow swatch.
          DoodleBadge(
            icon: glyph,
            blob: c.lamp.withValues(alpha: c.isDark ? 0.28 : 0.5),
            size: 44,
          ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: context.type.h3.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        ?end,
      ],
    );
  }
}
