part of '../home_showcase.dart';

/// Plans as a stack of full-width cards, one under the other. Each card rises
/// in as it scrolls into view and its bar fills to show how many lessons a
/// month the plan gives next to the biggest one. The learner's plan is
/// yellow and tagged. Every card is one button that opens the plans page.
class PlansStack extends StatelessWidget {
  const PlansStack({
    super.key,
    required this.plans,
    required this.onOpen,
    this.showCurrent = true,
  });

  /// False while a guardian is buying for a child: “Your plan” is theirs.
  final bool showCurrent;

  final List<PlanOffer> plans;
  final ValueChanged<PlanOffer> onOpen;

  @override
  Widget build(BuildContext context) {
    final most = plans.map((p) => p.lessonsPerMonth).reduce(math.max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        for (var i = 0; i < plans.length; i++)
          ScrollReveal(
            index: i,
            builder: (context, t) => _PlanCard(
              plan: plans[i],
              showCurrent: showCurrent,
              index: i,
              share: most == 0 ? 0 : plans[i].lessonsPerMonth / most,
              progress: t,
              onOpen: () => onOpen(plans[i]),
            ),
          ),
        Text(
          '${context.l10n.homePlansChartCaption} · ${context.l10n.homePlanTax}',
          textAlign: TextAlign.center,
          style: context.type.caption.copyWith(color: context.tokens.tx2),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.showCurrent,
    required this.index,
    required this.share,
    required this.progress,
    required this.onOpen,
  });

  final PlanOffer plan;
  final bool showCurrent;
  final int index;

  /// Lessons a month as a share of the biggest plan, 0 → 1.
  final double share;

  /// Reveal progress, 0 → 1: the bar grows with it.
  final double progress;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final fmt = context.fmt;
    final current = showCurrent && plan.isCurrent;
    final (icon, tone) = planBadge(index);
    final (blob, _) = tone.colors(c);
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
    final ink = current ? c.onLamp : c.tx;
    final soft = current ? c.onLamp : c.tx2;
    final edge = c.isDark ? c.lineStrong : c.tx;
    final radius = BorderRadius.circular(UsaydRadius.lg);
    return Semantics(
      button: true,
      label: label,
      onTap: onOpen,
      excludeSemantics: true,
      child: Material(
        color: current ? c.lamp : c.bgRaised,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: current ? edge : c.line,
            width: current ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(UsaydSpace.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s12,
              children: [
                Row(
                  spacing: UsaydSpace.s12,
                  children: [
                    DoodleBadge(
                      icon: icon,
                      blob: current ? c.bgRaised : blob,
                      size: 58,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: UsaydSpace.s2,
                        children: [
                          if (current) _YoursTag(label: l10n.homePlanYours),
                          Text(
                            name,
                            style: context.type.h3.copyWith(
                              color: ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            lessons,
                            style: context.type.caption.copyWith(color: soft),
                          ),
                        ],
                      ),
                    ),
                    if (!context.isChildAccount)
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: UsaydSpace.s12,
                              vertical: UsaydSpace.s6,
                            ),
                            decoration: BoxDecoration(
                              color: c.bgRaised,
                              borderRadius: BorderRadius.circular(
                                UsaydRadius.full,
                              ),
                              border: Border.all(color: c.line),
                            ),
                            child: PlanPriceText(
                              price: plan.price,
                              compact: true,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(UsaydRadius.full),
                    child: Stack(
                      children: [
                        Container(
                          height: 10,
                          color: current
                              ? c.bgRaised.withValues(alpha: 0.55)
                              : c.bgSunken,
                        ),
                        FractionallySizedBox(
                          widthFactor: (share * progress).clamp(0.04, 1),
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            height: 10,
                            decoration: BoxDecoration(
                              color: current ? c.onLamp : c.act,
                              borderRadius: BorderRadius.circular(
                                UsaydRadius.full,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _YoursTag extends StatelessWidget {
  const _YoursTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: UsaydSpace.s10,
        vertical: UsaydSpace.s2,
      ),
      decoration: BoxDecoration(
        color: c.onLamp,
        borderRadius: BorderRadius.circular(UsaydRadius.full),
      ),
      child: Text(
        label,
        style: context.type.labelS.copyWith(color: c.lamp, fontSize: 11.5),
      ),
    );
  }
}
