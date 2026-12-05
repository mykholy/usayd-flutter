import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';

/// Where a skeleton sits: on a page or card, or on the Night header glass.
enum SkeletonTone { surface, night }

/// One shimmer for a whole skeleton (USYD-759).
///
/// Every [SkeletonBlock] below it is lit by the same moving highlight,
/// measured in this widget's coordinates, so all the blocks shine as one
/// wave instead of each on its own. The wave starts at the reading start
/// (the right in Arabic), eases across, then rests before the next pass.
/// Kids gets a slower cycle. With reduced motion the blocks are still and
/// nothing ticks.
class Shimmer extends StatefulWidget {
  const Shimmer({
    super.key,
    required this.child,
    this.tone = SkeletonTone.surface,
  });

  final Widget child;
  final SkeletonTone tone;

  /// The nearest shimmer above [context], if any.
  static ShimmerState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShimmerScope>()?.state;

  @override
  State<Shimmer> createState() => ShimmerState();
}

class ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(vsync: this);
  TextDirection _direction = TextDirection.ltr;

  /// Share of each cycle spent sweeping; the rest is the pause.
  static const double sweepShare = 0.7;

  /// Ticks while the shimmer moves; the blocks repaint on it.
  Listenable get clock => _clock;

  SkeletonTone get tone => widget.tone;

  /// The direction the wave travels in (from the reading start).
  TextDirection get direction => _direction;

  /// This shimmer's box, which the highlight is measured against.
  RenderBox? get box {
    final object = context.findRenderObject();
    return object is RenderBox && object.hasSize ? object : null;
  }

  /// How far the wave has crossed, eased, from 0 (before the start edge)
  /// to 1 (past the end edge); null while it rests or motion is off.
  double? get crest {
    if (!_clock.isAnimating) return null;
    final v = _clock.value;
    if (v >= sweepShare) return null;
    return Curves.easeInOutSine.transform(v / sweepShare);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    if (!motion.enabled) {
      _clock
        ..stop()
        ..value = 0;
      return;
    }
    final cycle = Duration(milliseconds: motion.gentle ? 1900 : 1600);
    if (_clock.duration != cycle || !_clock.isAnimating) {
      _clock
        ..duration = cycle
        ..repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _direction = Directionality.of(context);
    return RepaintBoundary(
      child: _ShimmerScope(state: this, tone: widget.tone, child: widget.child),
    );
  }
}

class _ShimmerScope extends InheritedWidget {
  const _ShimmerScope({
    required this.state,
    required this.tone,
    required super.child,
  });

  final ShimmerState state;
  final SkeletonTone tone;

  @override
  bool updateShouldNotify(_ShimmerScope oldWidget) =>
      state != oldWidget.state || tone != oldWidget.tone;
}
