part of '../home_showcase.dart';

/// “349 SAR / month” · “٣٤٩ ر.س / شهريًا”. Formats integer minor units
/// (no floating point, no client maths); whole amounts drop “.00”. Without
/// an approved price it shows the owner slot (“Prices coming soon”).
class PlanPriceText extends StatelessWidget {
  const PlanPriceText({super.key, required this.price});

  final PlanPrice? price;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final p = price;
    if (p == null) {
      return ContentSlot.owner(
        slotKey: 'pricing.plan_price',
        safeState: Text(
          l10n.homePlanPriceSoon,
          style: context.type.title.copyWith(color: c.txAccent),
        ),
      );
    }
    final unit = math.pow(10, p.exponent).toInt();
    final whole = p.amountMinor % unit == 0;
    final amount = whole
        ? AmountDisplay.format(p.amountMinor ~/ unit, 0)
        : AmountDisplay.format(p.amountMinor, p.exponent);
    final figure = context.type.numeric.copyWith(
      fontSize: 28,
      height: 1.2,
      color: c.tx,
    );
    final small = context.type.bodyS.copyWith(color: c.tx2);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: context.fmt.digits(amount), style: figure),
          TextSpan(
            text: ' ${currencyLabel(l10n, p.currency)} ',
            style: context.type.title.copyWith(color: c.txAccent),
          ),
          TextSpan(text: l10n.homePlanPerMonth, style: small),
        ],
      ),
    );
  }
}

/// Localized currency for the codes the app's markets use.
String currencyLabel(AppLocalizations l10n, String code) => switch (code) {
  'SAR' => l10n.currencySar,
  'EGP' => l10n.currencyEgp,
  _ => code,
};

/// “Lessons this month · 3 of 8” with a progress bar (current plan only).
class PlanUsageMeter extends StatelessWidget {
  const PlanUsageMeter({super.key, required this.used, required this.total});

  final int used;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final fmt = context.fmt;
    final caption = context.type.caption.copyWith(color: c.tx2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s6,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.homePlanUsageLabel, style: caption)),
            Text(
              l10n.homePlanUsage(fmt.count(used), fmt.count(total)),
              style: context.type.label.copyWith(color: c.tx),
            ),
          ],
        ),
        ProgressBar(
          value: total == 0 ? 0 : used / total,
          label: l10n.homePlanUsageLabel,
          ok: true,
        ),
      ],
    );
  }
}
