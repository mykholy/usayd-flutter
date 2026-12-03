part of '../today_screen.dart';

/// Today's wird card.
class _WirdList extends StatelessWidget {
  const _WirdList({required this.items});

  final List<WirdTask> items;

  @override
  Widget build(BuildContext context) => UsaydCard(
    title: context.l10n.todayWirdTitle,
    icon: UsaydIcons.bookOpen,
    child: Column(
      children: [
        for (var i = 0; i < items.length; i++)
          _WirdRow(item: items[i], last: i == items.length - 1),
      ],
    ),
  );
}
