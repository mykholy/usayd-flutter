import 'package:material_ui/material_ui.dart';
import '../../foundation/usayd_icons.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';

part 'items/juz_cell.dart';
part 'items/juz_cell_style.dart';

/// Memory states shown on the map. Status comes only from teacher-verified
/// evidence; colour is always paired with text and an icon.
enum MemoryCellState { verified, reviewDue, inProgress, strengthen, notStarted }

/// One cell of the map.
class MemoryCellData {
  const MemoryCellData({
    required this.label,
    required this.stateLabel,
    required this.state,
    this.onTap,
  });

  final String label;
  final String stateLabel;
  final MemoryCellState state;
  final VoidCallback? onTap;
}

/// Juz grid (`.u-mem`). Column count follows the container width
/// (3 below 480 px, else 6), not the viewport.
class MemoryMapGrid extends StatelessWidget {
  const MemoryMapGrid({super.key, required this.cells});

  final List<MemoryCellData> cells;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth < 480 ? 3 : 6;
      final rows = <Widget>[];
      for (var i = 0; i < cells.length; i += columns) {
        final slice = cells.skip(i).take(columns).toList();
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s10,
              children: [
                for (final cell in slice) Expanded(child: _JuzCell(data: cell)),
                for (var k = slice.length; k < columns; k++)
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
        );
      }
      return Column(spacing: UsaydSpace.s10, children: rows);
    },
  );
}
