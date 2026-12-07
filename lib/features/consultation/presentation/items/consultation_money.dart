part of '../consultation_teachers_screen.dart';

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
