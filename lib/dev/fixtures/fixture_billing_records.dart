import '../../core/contracts/api_contract.dart';
import '../../features/subscription/domain/entities/billing_entities.dart';
import '../../features/subscription/domain/entities/subscription_entities.dart';
import 'fixture_time.dart';

const _method = LocalizedText(
  ar: 'بطاقة مدفوعة عبر المزوّد',
  en: 'Card, paid at the provider',
);

Money _sar(int minor) => Money(minor, 'SAR');

/// SAMPLE child billing (dev flavor only). The child is on the smaller plan,
/// so it is never mistaken for the guardian's own.
SubscriptionSummary childSummary(
  FixtureTime time,
  BillingStatus status, {
  required bool canResubscribe,
}) {
  if (status == BillingStatus.none) {
    return const SubscriptionSummary(status: BillingStatus.none);
  }
  final ended =
      status == BillingStatus.cancelled || status == BillingStatus.expired;
  return SubscriptionSummary(
    status: status,
    planName: const LocalizedText(ar: 'أساسي', en: 'Essential'),
    term: PlanTerm.monthly,
    nextChargeUtc: ended ? null : time.dayUtc(14, 9),
    nextCharge: ended ? null : const Money(19900, 'SAR'),
    autoRenews: !ended,
    endsAtUtc: ended ? time.dayUtc(-3, 9) : null,
    canResubscribe: ended && canResubscribe,
  );
}

InvoiceRecord childInvoice(FixtureTime time, String learnerId) => InvoiceRecord(
  id: '$learnerId-i1',
  number: 'INV-2026-0507',
  issuedAtUtc: time.dayUtc(-16, 9),
  amount: const Money(19900, 'SAR'),
);

/// SAMPLE: 15% VAT is inside the total, as the sample quote shows it. The
/// numbers are written here, not computed by the app.
PaymentRecord samplePayment(
  FixtureTime time,
  String id,
  int daysAgo,
  PaymentStatus s,
  int total, {
  bool eligible = false,
  LocalizedText planLine = const LocalizedText(
    ar: 'باقة منتظم — شهر',
    en: 'Steady plan, one month',
  ),
}) => PaymentRecord(
  id: id,
  atUtc: time.dayUtc(daysAgo, 9),
  amount: _sar(total),
  status: s,
  methodLabel: _method,
  providerReference: 'PRV-${id.toUpperCase()}-2041',
  refundEligible: eligible,
  lines: [
    PaymentLine(label: planLine, amount: _sar(total == 34900 ? 30348 : 17304)),
    PaymentLine(
      label: const LocalizedText(ar: 'ضريبة القيمة المضافة ١٥٪', en: 'VAT 15%'),
      amount: _sar(total == 34900 ? 4552 : 2596),
    ),
  ],
);
