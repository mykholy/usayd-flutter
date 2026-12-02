part of '../slide_to_confirm.dart';

class _SlideThumb extends StatelessWidget {
  const _SlideThumb({required this.phase, required this.colors});

  final SlidePhase phase;
  final _SlideColors colors;

  @override
  Widget build(BuildContext context) {
    final child = switch (phase) {
      SlidePhase.confirming => SizedBox.square(
        dimension: UsaydSize.iconM,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: colors.thumbIcon,
        ),
      ),
      SlidePhase.done => UsaydIcon(UsaydIcons.check, color: colors.thumbIcon),
      _ => UsaydIcon(
        UsaydIcons.arrowRight,
        color: colors.thumbIcon,
        directional: true,
      ),
    };
    return Container(
      width: UsaydSize.slideThumb,
      height: UsaydSize.slideThumb,
      decoration: BoxDecoration(
        color: colors.thumb,
        shape: BoxShape.circle,
        boxShadow: context.tokens.sh1,
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}
