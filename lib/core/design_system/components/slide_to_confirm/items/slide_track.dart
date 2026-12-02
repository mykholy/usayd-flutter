part of '../slide_to_confirm.dart';

class _SlideTrack extends StatelessWidget {
  const _SlideTrack({
    required this.tone,
    required this.label,
    required this.phase,
    required this.progress,
    required this.disabled,
    required this.onTravel,
  });

  final SlideToConfirmTone tone;
  final String label;
  final SlidePhase phase;
  final double progress;
  final bool disabled;
  final ValueChanged<double> onTravel;

  @override
  Widget build(BuildContext context) {
    final colors = _SlideColors.of(context, tone, disabled: disabled);
    final motion = context.motion;
    final animate = phase != SlidePhase.dragging;
    final duration = animate ? motion.slideReset : Duration.zero;
    final armed = phase == SlidePhase.armed;
    // A disabled slider must not pulse an invitation to swipe.
    final showChevrons =
        !disabled && (phase == SlidePhase.idle || phase == SlidePhase.dragging);
    return LayoutBuilder(
      builder: (context, c) {
        const pad = UsaydSpace.s4;
        final travel = (c.maxWidth - pad * 2 - UsaydSize.slideThumb).clamp(
          1.0,
          double.infinity,
        );
        onTravel(travel);
        return AnimatedContainer(
          duration: motion.fast,
          height: UsaydSize.slideTrack,
          decoration: BoxDecoration(
            color: colors.track,
            borderRadius: BorderRadius.circular(UsaydRadius.full),
            border: switch (colors.border) {
              final line? => Border.all(color: line),
              null => null,
            },
            boxShadow: armed
                ? [
                    BoxShadow(color: context.tokens.bgRaised, spreadRadius: 3),
                    BoxShadow(color: context.tokens.lamp, spreadRadius: 5),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              AnimatedPositionedDirectional(
                duration: duration,
                curve: UsaydMotion.ease,
                start: 0,
                top: 0,
                bottom: 0,
                width:
                    UsaydSize.slideTrack +
                    (c.maxWidth - UsaydSize.slideTrack) * progress,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.fill,
                    borderRadius: BorderRadius.circular(UsaydRadius.full),
                  ),
                ),
              ),
              PositionedDirectional(
                start: UsaydSize.slideTrack,
                end: UsaydSpace.s12,
                top: 0,
                bottom: 0,
                child: Row(
                  children: [
                    Expanded(
                      child: Opacity(
                        opacity: 1 - progress * 0.7,
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.label.copyWith(
                            color: colors.label,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (showChevrons) _SlideChevrons(color: colors.label),
                  ],
                ),
              ),
              AnimatedPositionedDirectional(
                duration: duration,
                curve: UsaydMotion.ease,
                start: pad + travel * progress,
                top: pad,
                child: _SlideThumb(phase: phase, colors: colors),
              ),
            ],
          ),
        );
      },
    );
  }
}
