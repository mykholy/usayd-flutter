part of '../home_showcase.dart';

/// Plans as a bar chart: one column per plan, taller for more lessons a
/// month, topped by its tier doodle. The learner's plan is yellow and
/// tagged. Every column is one button that opens the plans page.
class PlansChart extends StatelessWidget {
  const PlansChart({super.key, required this.plans, required this.onOpen});

  final List<PlanOffer> plans;
  final VoidCallback onOpen;

  static const double _minBar = 132;
  static const double _maxBar = 204;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final counts = [for (final p in plans) p.lessonsPerMonth];
    final lo = counts.reduce(math.min);
    final hi = counts.reduce(math.max);
    double barHeight(int n) => hi == lo
        ? _minBar
        : _minBar + (_maxBar - _minBar) * (n - lo) / (hi - lo);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: UsaydSpace.s10,
          children: [
            for (var i = 0; i < plans.length; i++)
              Expanded(
                child: _PlanBar(
                  plan: plans[i],
                  index: i,
                  height: barHeight(plans[i].lessonsPerMonth),
                  onOpen: onOpen,
                ),
              ),
          ],
        ),
        Container(
          height: 3,
          decoration: BoxDecoration(
            color: c.tx,
            borderRadius: BorderRadius.circular(UsaydRadius.full),
          ),
        ),
        const SizedBox(height: UsaydSpace.s8),
        Text(
          '${context.l10n.homePlansChartCaption} · ${context.l10n.homePlanTax}',
          textAlign: TextAlign.center,
          style: context.type.caption.copyWith(color: c.tx2),
        ),
      ],
    );
  }
}

class _PlanBar extends StatelessWidget {
  const _PlanBar({
    required this.plan,
    required this.index,
    required this.height,
    required this.onOpen,
  });

  final PlanOffer plan;
  final int index;
  final double height;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final fmt = context.fmt;
    final current = plan.isCurrent;
    final (icon, tone) = planBadge(index);
    final (blob, _) = tone.colors(c);
    final ink = current ? c.onLamp : c.tx;
    final soft = current ? c.onLamp : c.tx2;
    final name = context.loc(plan.name);
    final lessons = l10n.homePlanLessons(
      plan.lessonsPerMonth,
      fmt.count(plan.lessonsPerMonth),
      fmt.count(plan.minutesPerLesson),
    );
    final label = [
      name,
      lessons,
      if (!context.isChildAccount) planPriceLabel(context, plan.price),
      if (current) l10n.homePlanYours,
    ].join('. ');
    const radius = BorderRadius.vertical(top: Radius.circular(22));
    return Semantics(
      button: true,
      label: label,
      onTap: onOpen,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: UsaydSpace.s4,
        children: [
          if (current)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: UsaydSpace.s10,
                vertical: UsaydSpace.s2,
              ),
              decoration: BoxDecoration(
                color: c.act,
                borderRadius: BorderRadius.circular(UsaydRadius.full),
              ),
              child: Text(
                l10n.homePlanYours,
                textAlign: TextAlign.center,
                style: context.type.labelS.copyWith(
                  color: c.onAct,
                  fontSize: 11.5,
                ),
              ),
            ),
          DoodleBadge(icon: icon, blob: current ? c.lamp : blob, size: 52),
          Material(
            color: current ? c.lamp : blob,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: onOpen,
              child: Container(
                constraints: BoxConstraints(minHeight: height),
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  UsaydSpace.s6,
                  UsaydSpace.s14,
                  UsaydSpace.s6,
                  UsaydSpace.s14,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: UsaydSpace.s2,
                  children: [
                    Text(
                      fmt.count(plan.lessonsPerMonth),
                      style: context.type.numeric.copyWith(
                        fontSize: 30,
                        height: 1.2,
                        color: ink,
                      ),
                    ),
                    Text(
                      l10n.homePlanLessonsUnit(plan.lessonsPerMonth),
                      textAlign: TextAlign.center,
                      style: context.type.caption.copyWith(color: soft),
                    ),
                    const SizedBox(height: UsaydSpace.s6),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: context.type.label.copyWith(
                        color: ink,
                        fontSize: 14,
                      ),
                    ),
                    if (!context.isChildAccount) ...[
                      const SizedBox(height: UsaydSpace.s6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: UsaydSpace.s10,
                          vertical: UsaydSpace.s4,
                        ),
                        decoration: BoxDecoration(
                          color: c.bgRaised,
                          borderRadius: BorderRadius.circular(UsaydRadius.full),
                        ),
                        child: PlanPriceText(price: plan.price, compact: true),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
