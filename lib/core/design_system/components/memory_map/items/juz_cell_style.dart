part of '../memory_map_grid.dart';

class _JuzCellStyle {
  const _JuzCellStyle(this.background, this.foreground, this.accent, this.icon);

  final Color background;
  final Color foreground;
  final Color accent;
  final IconData? icon;

  static _JuzCellStyle of(UsaydColors c, MemoryCellState state) =>
      switch (state) {
        MemoryCellState.verified => _JuzCellStyle(
          c.okBg,
          c.ok,
          c.lamp,
          UsaydIcons.circleCheck,
        ),
        MemoryCellState.reviewDue => _JuzCellStyle(
          c.warnBg,
          c.warn,
          c.warn,
          UsaydIcons.clock,
        ),
        MemoryCellState.inProgress => _JuzCellStyle(
          c.infoBg,
          c.info,
          c.info,
          UsaydIcons.circleDashed,
        ),
        MemoryCellState.strengthen => _JuzCellStyle(
          c.clayBg,
          c.clay,
          c.clay,
          UsaydIcons.triangleAlert,
        ),
        MemoryCellState.notStarted => _JuzCellStyle(
          c.bgSunken,
          c.tx2,
          c.tx3,
          null,
        ),
      };
}
