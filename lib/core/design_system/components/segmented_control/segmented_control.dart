import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

part 'items/segment.dart';

/// One option of a [SegmentedControl].
class SegmentOption<T> {
  const SegmentOption({
    required this.value,
    required this.label,
    this.icon,
    this.badge,
  });

  final T value;
  final String label;

  /// Optional leading glyph (decorative; the label carries the meaning).
  final IconData? icon;

  /// Optional count pill after the label (e.g. “3”); also spoken.
  final String? badge;
}

/// 2–3 option segmented control (`.u-seg`) with radio semantics.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.expand = false,
  });

  final List<SegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final segments = [
      for (final o in options)
        _Segment(
          label: o.label,
          icon: o.icon,
          badge: o.badge,
          selected: o.value == selected,
          onTap: () => onChanged(o.value),
          expand: expand,
        ),
    ];
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(UsaydSpace.s2 + 1),
        decoration: BoxDecoration(
          color: c.bgSubtle,
          borderRadius: BorderRadius.circular(UsaydRadius.md),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          spacing: UsaydSpace.s2,
          children: segments,
        ),
      ),
    );
  }
}
