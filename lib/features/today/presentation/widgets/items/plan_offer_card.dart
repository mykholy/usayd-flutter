part of '../home_showcase.dart';

/// Plan card (UX-MOBILE-015/018). The learner's current plan is set in an
/// [OrnateFrame] with a “Your plan” chip; others offer “Switch to this
/// plan”. The price is the owner `pricing.plan_price` slot — until the
/// market's price book is approved it reads “Prices coming soon”.
class PlanOfferCard extends StatelessWidget {
  const PlanOfferCard({
    super.key,
    required this.plan,
    required this.index,
    required this.onSwitch,
  });

  final PlanOffer plan;

  /// Position in the catalogue (tier badge).
  final int index;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final fmt = context.fmt;
    final (icon, tone) = planBadge(index);
    final (bg, fg) = tone.colors(c);
    final current = plan.isCurrent;
    final used = plan.lessonsUsed;
    final card = UsaydCard(
      variant: current ? UsaydCardVariant.featured : UsaydCardVariant.raised,
      padding: const EdgeInsets.all(UsaydSpace.s16),
      fill: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s10,
        children: [
          Row(
            spacing: UsaydSpace.s10,
            children: [
              ZelligeBadge(
                icon: icon,
                background: bg,
                foreground: fg,
                size: 44,
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(context.loc(plan.name), style: context.type.h3),
                ),
              ),
            ],
          ),
          Text(
            l10n.homePlanLessons(
              plan.lessonsPerMonth,
              fmt.count(plan.lessonsPerMonth),
              fmt.count(plan.minutesPerLesson),
            ),
            style: context.type.bodyS.copyWith(color: c.tx2),
          ),
          Container(height: UsaydSize.hairline, color: c.line),
          PlanPriceText(price: plan.price),
          Text(
            l10n.homePlanTax,
            style: context.type.caption.copyWith(color: c.tx2),
          ),
          if (current && used != null)
            PlanUsageMeter(used: used, total: plan.lessonsPerMonth),
          const Spacer(),
          if (current)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusChip(
                label: l10n.homePlanYours,
                tone: ChipTone.ok,
                icon: UsaydIcons.badgeCheck,
              ),
            )
          else
            UsaydButton(
              label: l10n.homePlanSwitch,
              variant: UsaydButtonVariant.secondary,
              expand: true,
              onPressed: onSwitch,
            ),
        ],
      ),
    );
    return current ? OrnateFrame(child: card) : card;
  }
}
