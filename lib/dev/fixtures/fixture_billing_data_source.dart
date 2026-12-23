import '../../core/common/models/failure.dart';
import '../../core/contracts/api_contract.dart';
import '../../features/subscription/data/datasources/billing_remote_data_source.dart';
import '../../features/subscription/domain/entities/billing_entities.dart';
import '../../features/subscription/domain/entities/subscription_entities.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

const _plan = LocalizedText(ar: 'منتظم', en: 'Steady');
const _method = LocalizedText(
  ar: 'بطاقة مدفوعة عبر المزوّد',
  en: 'Card, paid at the provider',
);

Money _sar(int minor) => Money(minor, 'SAR');

/// SAMPLE billing backend (dev flavor only). Not approved data (O-02): the
/// amounts are made up, and the sample server decides every state so the app
/// never has to. The dev menu's “empty” state plays a learner who never
/// subscribed.
class FixtureBillingDataSource implements BillingRemoteDataSource {
  FixtureBillingDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  /// Dev menu and tests: which of the seven cards the sample server returns.
  BillingStatus status = BillingStatus.active;

  /// Dev menu and tests: whether a cancelled or ended plan may be bought
  /// again (the server's call, per policy).
  bool canResubscribe = true;

  /// Tests: the last invoice id whose link was asked for.
  String? lastLinkFor;

  bool get _none => status == BillingStatus.none;

  @override
  Future<SubscriptionSummary> getSummary() => scenario.run(
    _summary,
    empty: () => const SubscriptionSummary(status: BillingStatus.none),
  );

  SubscriptionSummary _summary() => switch (status) {
    BillingStatus.none => const SubscriptionSummary(status: BillingStatus.none),
    BillingStatus.pendingPayment => const SubscriptionSummary(
      status: BillingStatus.pendingPayment,
      planName: _plan,
      term: PlanTerm.monthly,
    ),
    BillingStatus.active => SubscriptionSummary(
      status: status,
      planName: _plan,
      term: PlanTerm.monthly,
      nextChargeUtc: time.dayUtc(21, 9),
      nextCharge: _sar(34900),
      autoRenews: true,
    ),
    BillingStatus.renewalDueSoon => SubscriptionSummary(
      status: status,
      planName: _plan,
      term: PlanTerm.monthly,
      nextChargeUtc: time.dayUtc(3, 9),
      nextCharge: _sar(37900),
      autoRenews: true,
      priceChange: const LocalizedText(
        ar: 'سيتغيّر سعر التجديد عن السعر الحالي.',
        en: 'The renewal price is different from the current one.',
      ),
    ),
    BillingStatus.pastDue => SubscriptionSummary(
      status: status,
      planName: _plan,
      term: PlanTerm.monthly,
      nextChargeUtc: time.dayUtc(-1, 9),
      nextCharge: _sar(34900),
      autoRenews: true,
      issue: const LocalizedText(
        ar: 'تعذّر خصم مبلغ التجديد.',
        en: 'The renewal payment did not go through.',
      ),
      atRisk: const LocalizedText(
        ar: 'قد تتوقف حصصك القادمة إن لم يتم السداد.',
        en: 'Your upcoming lessons may stop if it is not paid.',
      ),
    ),
    BillingStatus.cancelled => SubscriptionSummary(
      status: status,
      planName: _plan,
      term: PlanTerm.monthly,
      endsAtUtc: time.dayUtc(12, 9),
      canResubscribe: canResubscribe,
    ),
    BillingStatus.expired => SubscriptionSummary(
      status: status,
      planName: _plan,
      term: PlanTerm.monthly,
      endsAtUtc: time.dayUtc(-5, 9),
      canResubscribe: canResubscribe,
      unusedCreditsNote: const LocalizedText(
        ar: 'تبقى الحصص غير المستخدمة صالحة حسب السياسة المعتمدة.',
        en: 'Unused credits stay valid as the approved policy says.',
      ),
    ),
  };

  /// SAMPLE wallet: every balance type and every reason once.
  @override
  Future<CreditWallet> getWallet() => scenario.run(
    () => _none
        ? const CreditWallet()
        : CreditWallet(
            balance: CreditBalance(
              available: 3,
              reserved: 2,
              consumed: 11,
              returned: 1,
              expired: 1,
              expiringSoon: 1,
              expiringOnUtc: time.dayUtc(9, 9),
            ),
            history: [
              for (var i = 0; i < CreditReason.values.length; i++)
                CreditEntry(
                  id: 'c$i',
                  atUtc: time.dayUtc(-i - 1, 9),
                  reason: CreditReason.values[i],
                  change: switch (CreditReason.values[i]) {
                    CreditReason.booked ||
                    CreditReason.done ||
                    CreditReason.lateCancel ||
                    CreditReason.expired => -1,
                    _ => 1,
                  },
                ),
            ],
          ),
    empty: () => const CreditWallet(),
  );

  @override
  Future<List<PaymentRecord>> getPayments() => scenario.run(
    () => _none
        ? const []
        : [
            if (status == BillingStatus.pendingPayment)
              _payment('p4', 0, PaymentStatus.pending, 34900),
            if (status == BillingStatus.pastDue)
              _payment('p5', -1, PaymentStatus.failed, 34900),
            _payment('p1', -30, PaymentStatus.succeeded, 34900, eligible: true),
            _payment('p2', -60, PaymentStatus.succeeded, 34900),
            _payment('p3', -90, PaymentStatus.refunded, 19900),
          ],
    empty: () => const [],
  );

  /// SAMPLE: 15% VAT is inside the total, as the sample quote shows it. The
  /// numbers are written here, not computed by the app.
  PaymentRecord _payment(
    String id,
    int daysAgo,
    PaymentStatus s,
    int total, {
    bool eligible = false,
  }) => PaymentRecord(
    id: id,
    atUtc: time.dayUtc(daysAgo, 9),
    amount: _sar(total),
    status: s,
    methodLabel: _method,
    providerReference: 'PRV-${id.toUpperCase()}-2041',
    refundEligible: eligible,
    lines: [
      PaymentLine(
        label: const LocalizedText(
          ar: 'باقة منتظم — شهر',
          en: 'Steady plan, one month',
        ),
        amount: _sar(total == 34900 ? 30348 : 17304),
      ),
      PaymentLine(
        label: const LocalizedText(
          ar: 'ضريبة القيمة المضافة ١٥٪',
          en: 'VAT 15%',
        ),
        amount: _sar(total == 34900 ? 4552 : 2596),
      ),
    ],
  );

  @override
  Future<List<InvoiceRecord>> getInvoices() => scenario.run(
    () => _none
        ? const []
        : [
            InvoiceRecord(
              id: 'i1',
              number: 'INV-2026-0412',
              issuedAtUtc: time.dayUtc(-30, 9),
              amount: _sar(34900),
            ),
            InvoiceRecord(
              id: 'r1',
              number: 'RCT-2026-0412',
              issuedAtUtc: time.dayUtc(-30, 9),
              amount: _sar(34900),
              kind: InvoiceKind.receipt,
            ),
            InvoiceRecord(
              id: 'i2',
              number: 'INV-2026-0311',
              issuedAtUtc: time.dayUtc(-60, 9),
              amount: _sar(34900),
            ),
          ],
    empty: () => const [],
  );

  @override
  Future<Uri> getInvoiceLink(String invoiceId) => scenario.run(() {
    if (invoiceId == 'gone') throw const Failure('NOT_FOUND', code: 404);
    lastLinkFor = invoiceId;
    return Uri.https('files.sample.usayd.test', '/invoices/$invoiceId.pdf', {
      'sig': 'sample',
    });
  });
}
