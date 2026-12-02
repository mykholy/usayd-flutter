import 'package:material_ui/material_ui.dart';

import '../tokens/token_context.dart';
import '../tokens/usayd_spacing.dart';

/// Visible keyboard / switch-access focus ring: 2 px focus colour + halo.
///
/// Wraps an interactive child; the ring appears only while a descendant has
/// keyboard focus (traditional highlight mode), not on touch.
class UsaydFocusRing extends StatefulWidget {
  const UsaydFocusRing({
    super.key,
    required this.child,
    this.radius = UsaydRadius.md,
    this.ringWidth = UsaydSize.focusRing,
  });

  final Widget child;
  final double radius;
  final double ringWidth;

  @override
  State<UsaydFocusRing> createState() => _UsaydFocusRingState();
}

class _UsaydFocusRingState extends State<UsaydFocusRing> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final keyboard =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final show = _focused && keyboard;
    final focus = context.tokens.focus;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (value) => setState(() => _focused = value),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          border: show
              ? Border.all(color: focus, width: widget.ringWidth)
              : null,
          boxShadow: show
              ? [BoxShadow(color: focus.withValues(alpha: 0.25), blurRadius: 6)]
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}
