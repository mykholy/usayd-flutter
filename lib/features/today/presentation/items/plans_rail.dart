part of '../today_screen.dart';

/// Plans (UX-MOBILE-015/018 on Today): the plans as a bar chart, the
/// learner's usage this month, a change-plan button, then what every plan
/// includes.
class _PlansSection extends StatelessWidget {
  const _PlansSection({required this.plans});

  final List<PlanOffer> plans;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void openPlans() => context.push(AppRoute.web(WebDestination.plans));
    PlanOffer? current;
    for (final p in plans) {
      if (p.isCurrent) current = p;
    }
    final used = current?.lessonsUsed;
    return HomeSection(
      title: l10n.homePlansTitle,
      note: l10n.homePlansNote,
      actionLabel: l10n.homePlansAll,
      onAction: openPlans,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s16,
        children: [
          PlansChart(plans: plans, onOpen: openPlans),
          if (current != null && used != null)
            PlanUsageMeter(used: used, total: current.lessonsPerMonth),
          UsaydButton(
            label: l10n.homePlanChange,
            variant: UsaydButtonVariant.secondary,
            trailingIcon: UsaydIcons.arrowRight,
            expand: true,
            onPressed: openPlans,
          ),
          const _PlanIncludesCard(),
        ],
      ),
    );
  }
}

/// “Every plan includes” checklist.
class _PlanIncludesCard extends StatelessWidget {
  const _PlanIncludesCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final items = [
      l10n.homePlanInclude1,
      l10n.homePlanInclude2,
      l10n.homePlanInclude3,
      l10n.homePlanInclude4,
    ];
    return UsaydCard(
      variant: UsaydCardVariant.featured,
      title: l10n.homePlanIncludes,
      icon: UsaydIcons.badgeCheck,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s8,
        children: [
          for (final item in items)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: UsaydSpace.s10,
              children: [
                Container(
                  margin: const EdgeInsetsDirectional.only(top: UsaydSpace.s2),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: c.ok,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(UsaydIcons.check, size: 13, color: c.bgRaised),
                ),
                Expanded(child: Text(item, style: context.type.bodyS)),
              ],
            ),
        ],
      ),
    );
  }
}

/// Horizontal rail of equal-height cards; scrolls past the gutter.
class _HomeRail extends StatelessWidget {
  const _HomeRail({
    required this.label,
    required this.itemWidth,
    required this.children,
  });

  final String label;
  final double itemWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: label,
    explicitChildNodes: true,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s12,
          children: [
            for (final child in children)
              SizedBox(width: itemWidth, child: child),
          ],
        ),
      ),
    ),
  );
}
