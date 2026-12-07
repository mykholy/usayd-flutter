part of '../today_screen.dart';

/// Today's wird: one soft tile per task (butter for reviews, mint for new
/// memorization).
class _WirdList extends StatelessWidget {
  const _WirdList({required this.items});

  final List<WirdTask> items;

  @override
  Widget build(BuildContext context) => HomeSection(
    title: context.l10n.todayWirdTitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s10,
      children: [for (final item in items) _WirdRow(item: item)],
    ),
  );
}
