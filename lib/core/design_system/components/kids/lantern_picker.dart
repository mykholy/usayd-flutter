import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_illustration.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

part 'items/lantern_option_tile.dart';

/// One lantern colour option.
class LanternOption<T> {
  const LanternOption({
    required this.value,
    required this.label,
    required this.asset,
  });

  final T value;
  final String label;
  final String asset;
}

/// Lantern colour radio group (`.k-lanopt`): gold / mint / sky / coral.
class LanternPicker<T> extends StatelessWidget {
  const LanternPicker({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<LanternOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: UsaydSpace.s12,
    runSpacing: UsaydSpace.s12,
    children: [
      for (final o in options)
        _LanternOptionTile(
          label: o.label,
          asset: o.asset,
          selected: o.value == selected,
          onTap: () => onChanged(o.value),
        ),
    ],
  );
}
