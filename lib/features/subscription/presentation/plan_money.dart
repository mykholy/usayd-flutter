import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/design_system.dart';
import '../../../shared/widgets/context_format.dart';
import '../../today/presentation/widgets/home_showcase.dart';
import '../domain/entities/billing_entities.dart';
import '../domain/entities/subscription_entities.dart';

/// “349 SAR” · “٣٤٩ ر.س”: integer minor units, no floating point; whole
/// amounts drop “.00”. Never computes a price: it only formats one.
String planMoney(
  BuildContext context,
  int amountMinor,
  String currency, {
  int exponent = 2,
}) {
  final unit = math.pow(10, exponent).toInt();
  final amount = amountMinor % unit == 0
      ? AmountDisplay.format(amountMinor ~/ unit, 0)
      : AmountDisplay.format(amountMinor, exponent);
  return '${context.fmt.digits(amount)} '
      '${currencyLabel(context.l10n, currency)}';
}

extension PlanTermLabels on PlanTerm {
  String label(BuildContext context) => switch (this) {
    PlanTerm.monthly => context.l10n.planTermMonthly,
    PlanTerm.quarterly => context.l10n.planTermQuarterly,
    PlanTerm.annual => context.l10n.planTermAnnual,
  };

  String billed(BuildContext context) => switch (this) {
    PlanTerm.monthly => context.l10n.planBilledMonthly,
    PlanTerm.quarterly => context.l10n.planBilledQuarterly,
    PlanTerm.annual => context.l10n.planBilledAnnual,
  };
}

extension MoneyText on Money {
  /// The amount as the server sent it, in the learner's digits.
  String text(BuildContext context) =>
      planMoney(context, minor, currency, exponent: exponent);
}
