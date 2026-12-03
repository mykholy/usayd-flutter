part of '../today_screen.dart';

/// One wird row: surah name + ayah range reference only.
class _WirdRow extends StatelessWidget {
  const _WirdRow({required this.item, required this.last});

  final WirdTask item;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final surah = context.loc(item.surah);
    final from = fmt.count(item.fromAyah);
    final to = fmt.count(item.toAyah);
    final review = item.kind == WirdTaskKind.review;
    return ListRow(
      leadingIcon: review ? UsaydIcons.refreshCw : UsaydIcons.sparkles,
      title: review
          ? l10n.todayWirdReview(surah, from, to)
          : l10n.todayWirdNew(surah, from, to),
      subtitle: review ? l10n.todayWirdDue : l10n.todayWirdFromPlan,
      showDivider: !last,
    );
  }
}
