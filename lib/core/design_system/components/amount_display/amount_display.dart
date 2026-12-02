import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import '../content_slot/content_slot.dart';

/// Money display (`.u-amount`): large tabular figure + smaller currency,
/// always LTR. Input is integer minor units + ISO 4217 code + exponent
/// (3-decimal currencies supported). Never computes prices on the client.
///
/// When [amountMinor] is null the price is not approved (O-02) and an owner
/// content slot is shown instead.
class AmountDisplay extends StatelessWidget {
  const AmountDisplay({
    super.key,
    required this.amountMinor,
    required this.currency,
    required this.exponent,
    required this.slotKey,
  });

  final int? amountMinor;
  final String currency;
  final int exponent;
  final String slotKey;

  /// Formats minor units without floating point (e.g. 12345, 3 → 12.345).
  static String format(int minor, int exponent) {
    final negative = minor < 0;
    final digits = minor.abs().toString().padLeft(exponent + 1, '0');
    final whole = digits.substring(0, digits.length - exponent);
    final fraction = exponent == 0 ? '' : '.${digits.substring(whole.length)}';
    final grouped = whole.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '${negative ? '-' : ''}$grouped$fraction';
  }

  @override
  Widget build(BuildContext context) {
    final minor = amountMinor;
    if (minor == null) {
      return ContentSlot.owner(
        slotKey: slotKey,
        safeState: const SizedBox.shrink(),
      );
    }
    final t = context.type;
    final c = context.tokens;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: UsaydSpace.s6,
        children: [
          Text(
            format(minor, exponent),
            style: t.numeric.copyWith(fontSize: 48, height: 60 / 48),
          ),
          Text(currency, style: t.h3.copyWith(color: c.tx3)),
        ],
      ),
    );
  }
}
