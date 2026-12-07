import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/design_system.dart';
import '../../../shared/widgets/context_format.dart';
import '../../today/presentation/widgets/home_showcase.dart';
import '../domain/entities/consultation_entities.dart';

/// “89 SAR” · “٨٩ ر.س”: integer minor units, no floating point; whole
/// amounts drop “.00”.
String consultationMoney(BuildContext context, ConsultationPrice price) {
  final unit = math.pow(10, price.exponent).toInt();
  final amount = price.amountMinor % unit == 0
      ? AmountDisplay.format(price.amountMinor ~/ unit, 0)
      : AmountDisplay.format(price.amountMinor, price.exponent);
  return '${context.fmt.digits(amount)} '
      '${currencyLabel(context.l10n, price.currency)}';
}

/// “30 min” · “٣٠ دقيقة”.
String consultationLength(BuildContext context, int minutes) =>
    context.l10n.consultationMinutes(context.fmt.count(minutes));
