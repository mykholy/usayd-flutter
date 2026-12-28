part of '../home_showcase.dart';

/// “349 SAR / month” · “٣٤٩ ر.س / شهريًا”. Formats integer minor units
/// (no floating point, no client maths); whole amounts drop “.00”. Without
/// an approved price, or with `checkout_v1` off (USYD-784), it shows the
/// owner slot (“Prices coming soon”).
class PlanPriceText extends StatelessWidget {
  const PlanPriceText({super.key, required this.price, this.compact = false});

  final PlanPrice? price;

  /// Small figure without “/ month”, for the price pill in [PlansStack]
  /// (its caption says the prices are monthly).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    // A child never sees a price, even if a caller forgets to hide it
    // (USYD-783).
    if (context.isChildAccount) return const SizedBox.shrink();
    final c = context.tokens;
    final l10n = context.l10n;
    final p = _shownPrice(price);
    if (p == null) {
      return ContentSlot.owner(
        slotKey: 'pricing.plan_price',
        safeState: Text(
          l10n.homePlanPriceSoon,
          textAlign: TextAlign.center,
          style: (compact ? context.type.labelS : context.type.title).copyWith(
            color: c.txAccent,
          ),
        ),
      );
    }
    final amount = _planAmount(p);
    final figure = context.type.numeric.copyWith(
      fontSize: compact ? 17 : 28,
      height: 1.2,
      color: c.tx,
    );
    final small = context.type.bodyS.copyWith(color: c.tx2);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: context.fmt.digits(amount), style: figure),
          TextSpan(
            text: ' ${currencyLabel(l10n, p.currency)}${compact ? '' : ' '}',
            style: (compact ? context.type.labelS : context.type.title)
                .copyWith(color: c.txAccent),
          ),
          if (!compact) TextSpan(text: l10n.homePlanPerMonth, style: small),
        ],
      ),
    );
  }
}

/// No price reaches the screen while `checkout_v1` is off, whatever the
/// server sent.
PlanPrice? _shownPrice(PlanPrice? price) =>
    sl<FeatureFlags>().checkoutV1 ? price : null;

/// Integer minor units → display amount; whole amounts drop “.00”.
String _planAmount(PlanPrice p) {
  final unit = math.pow(10, p.exponent).toInt();
  return p.amountMinor % unit == 0
      ? AmountDisplay.format(p.amountMinor ~/ unit, 0)
      : AmountDisplay.format(p.amountMinor, p.exponent);
}

/// The price as one phrase for screen readers (“199 SAR / month”).
String planPriceLabel(BuildContext context, PlanPrice? price) {
  final l10n = context.l10n;
  if (context.isChildAccount) return '';
  final shown = _shownPrice(price);
  if (shown == null) return l10n.homePlanPriceSoon;
  final amount = context.fmt.digits(_planAmount(shown));
  return '$amount ${currencyLabel(l10n, shown.currency)} '
      '${l10n.homePlanPerMonth}';
}

/// Localized currency for the codes the app's markets use.
String currencyLabel(AppLocalizations l10n, String code) => switch (code) {
  'SAR' => l10n.currencySar,
  'EGP' => l10n.currencyEgp,
  _ => code,
};

/// “Lessons this month · 3 of 8” on an ink strip with a yellow bar
/// (current plan only).
class PlanUsageMeter extends StatelessWidget {
  const PlanUsageMeter({super.key, required this.used, required this.total});

  final int used;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final fmt = context.fmt;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        UsaydSpace.s20,
        UsaydSpace.s14,
        UsaydSpace.s20,
        UsaydSpace.s16,
      ),
      decoration: BoxDecoration(
        color: c.bgBrand,
        borderRadius: BorderRadius.circular(UsaydRadius.lg),
        border: c.isDark ? Border.all(color: c.line) : null,
      ),
      child: SurfaceTone(
        night: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s10,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.homePlanUsageLabel,
                    style: context.type.bodyS.copyWith(color: c.txOnBrand),
                  ),
                ),
                Text(
                  l10n.homePlanUsage(fmt.count(used), fmt.count(total)),
                  style: context.type.h3.copyWith(color: c.lamp),
                ),
              ],
            ),
            ProgressBar(
              value: total == 0 ? 0 : used / total,
              label: l10n.homePlanUsageLabel,
              onNight: true,
            ),
          ],
        ),
      ),
    );
  }
}
