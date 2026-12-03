part of '../mission_card.dart';

/// Step dots joined by bars (`.k-steps`). Decorative: the steps text below
/// carries the meaning.
class _MissionSteps extends StatelessWidget {
  const _MissionSteps({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final dots = <Widget>[];
    for (var i = 1; i <= count; i++) {
      final on = i <= current;
      dots.add(
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? c.ok : c.bgRaised,
            border: on ? null : Border.all(color: c.lineStrong, width: 2),
          ),
          child: Text(
            '$i',
            style: context.type.labelS.copyWith(
              color: on ? UsaydPalette.onOk : c.tx2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
      if (i < count) {
        dots.add(
          Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: UsaydSpace.s6),
              decoration: BoxDecoration(
                color: c.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        );
      }
    }
    return ExcludeSemantics(child: Row(children: dots));
  }
}
