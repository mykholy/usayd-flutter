part of '../home_showcase.dart';

/// “Every plan includes” checklist.
class PlanIncludesCard extends StatelessWidget {
  const PlanIncludesCard({super.key});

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
