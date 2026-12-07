part of '../today_screen.dart';

/// One wird tile: surah name + ayah range reference only.
class _WirdRow extends StatelessWidget {
  const _WirdRow({required this.item});

  final WirdTask item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final fmt = context.fmt;
    final surah = context.loc(item.surah);
    final from = fmt.count(item.fromAyah);
    final to = fmt.count(item.toAyah);
    final review = item.kind == WirdTaskKind.review;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(UsaydSpace.s12),
        decoration: BoxDecoration(
          color: review ? c.warnBg : c.okBg,
          borderRadius: BorderRadius.circular(UsaydRadius.lg),
        ),
        child: Row(
          spacing: UsaydSpace.s12,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: c.bgRaised,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  review ? UsaydIcons.refreshCw : UsaydIcons.sparkles,
                  size: UsaydSize.iconM,
                  color: c.tx,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review
                        ? l10n.todayWirdReview(surah, from, to)
                        : l10n.todayWirdNew(surah, from, to),
                    style: context.type.title,
                  ),
                  Text(
                    review ? l10n.todayWirdDue : l10n.todayWirdFromPlan,
                    style: context.type.bodyS.copyWith(color: c.tx2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
