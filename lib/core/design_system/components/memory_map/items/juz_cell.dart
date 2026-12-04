part of '../memory_map_grid.dart';

class _JuzCell extends StatelessWidget {
  const _JuzCell({required this.data});

  final MemoryCellData data;

  @override
  Widget build(BuildContext context) {
    final style = _JuzCellStyle.of(context.tokens, data.state);
    final t = context.type;
    final glyph = style.icon;
    final cell = Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsetsDirectional.fromSTEB(
        UsaydSpace.s12,
        UsaydSpace.s10,
        UsaydSpace.s10,
        UsaydSpace.s10,
      ),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(UsaydRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: UsaydSpace.s2,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data.label,
                  style: t.labelS.copyWith(
                    color: context.tokens.tx,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (glyph != null) Icon(glyph, size: 12, color: style.accent),
            ],
          ),
          Text(
            data.stateLabel,
            style: t.caption.copyWith(color: style.foreground),
          ),
        ],
      ),
    );
    final tap = data.onTap;
    return Semantics(
      button: tap != null,
      label: '${data.label}, ${data.stateLabel}',
      onTap: tap,
      excludeSemantics: true,
      child: tap == null
          ? cell
          : Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(UsaydRadius.md),
                onTap: tap,
                child: cell,
              ),
            ),
    );
  }
}
