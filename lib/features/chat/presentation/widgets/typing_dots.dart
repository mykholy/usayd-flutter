import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

/// Three dots rising in turn; still dots with reduced motion.
class TypingDots extends StatefulWidget {
  const TypingDots({super.key, required this.color, this.dot = 5});

  final Color color;

  /// Dot diameter.
  final double dot;

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.motion.enabled) {
      if (!_controller.isAnimating) unawaited(_controller.repeat());
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        for (var i = 0; i < 3; i++)
          Transform.translate(
            offset: Offset(0, -widget.dot / 2 * _wave(_controller.value, i)),
            child: Container(
              width: widget.dot,
              height: widget.dot,
              decoration: BoxDecoration(
                color: widget.color.withValues(
                  alpha: 0.45 + 0.55 * _wave(_controller.value, i),
                ),
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    ),
  );

  /// 0 → 1 → 0 for dot [i], a third of the cycle after the previous one.
  static double _wave(double v, int i) {
    final p = (v - i / 3) % 1;
    return p < 0.4 ? Curves.easeInOut.transform(1 - (p - 0.2).abs() / 0.2) : 0;
  }
}
