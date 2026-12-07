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
    void openPlans() => context.push(AppRoute.plans);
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
          const PlanIncludesCard(),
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
